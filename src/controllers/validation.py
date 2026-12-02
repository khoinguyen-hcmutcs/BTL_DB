"""
Input parsing and validation shared by all controllers.

Every parser returns a (value, error) pair, like the services do: `error` is None when
the input is valid, otherwise a human-readable message for a 400 response.

Fields are described once and checked by `parse_body`, `parse_query` or `parse_object`:

    data, err = parse_body({
        "name": string(max_length=100),
        "is_virtual": boolean(required=False, default=False),
    })
    if err:
        return error_response(err, 400)

- A missing required field gives "<field> is required".
- A missing optional field is left out of the result, unless a `default` is given.
- Unknown fields are ignored.
"""
import copy
import re
from datetime import date

from flask import request

INT_MAX = 2_147_483_647                  # INT columns (ids, quantities)
BIGINT_MAX = 9_223_372_036_854_775_807   # BIGINT columns (money)
PASSWORD_MAX_LENGTH = 128                # TODO: adjust to the hashing algorithm used by the auth service

_MISSING = object()
_INT_RE = re.compile(r"-?[0-9]+")
_ID_RE = re.compile(r"[0-9]+")
_DATE_RE = re.compile(r"[0-9]{4}-[0-9]{2}-[0-9]{2}")


class Field:
    """One input field. Build it with the factory functions below."""

    def __init__(self, parse, required=True, default=_MISSING):
        self.parse = parse          # parse(name, value, query) -> (value, error)
        self.required = required
        self.default = default


def _is_int(value):
    return isinstance(value, int) and not isinstance(value, bool)


# ---------------------------------------------------------------- scalar fields
def integer(min_value=None, max_value=None, required=True, default=_MISSING):
    def parse(name, value, query):
        if query:
            if not (isinstance(value, str) and _INT_RE.fullmatch(value)):
                return None, f"{name} must be an integer"
            value = int(value)
        elif not _is_int(value):
            return None, f"{name} must be an integer"
        if min_value is not None and value < min_value:
            return None, f"{name} must be at least {min_value}"
        if max_value is not None and value > max_value:
            return None, f"{name} must be at most {max_value}"
        return value, None
    return Field(parse, required, default)


def identifier(required=True, default=_MISSING):
    """A database ID: positive INT."""
    return integer(1, INT_MAX, required, default)


def quantity(required=True, default=_MISSING):
    """A quantity: greater than 0."""
    return integer(1, INT_MAX, required, default)


def money(required=True, default=_MISSING):
    """An amount of money: integer, not negative."""
    return integer(0, BIGINT_MAX, required, default)


def string(max_length=None, allow_empty=False, strip=True, required=True, default=_MISSING):
    def parse(name, value, query):
        if not isinstance(value, str):
            return None, f"{name} must be a string"
        if strip:
            value = value.strip()
        if not allow_empty and not value:
            return None, f"{name} must not be empty"
        if max_length is not None and len(value) > max_length:
            return None, f"{name} must be at most {max_length} characters"
        return value, None
    return Field(parse, required, default)


def choice(options, required=True, default=_MISSING):
    def parse(name, value, query):
        if not isinstance(value, str) or value not in options:
            return None, f"{name} must be one of: {', '.join(options)}"
        return value, None
    return Field(parse, required, default)


def boolean(required=True, default=_MISSING):
    def parse(name, value, query):
        if query:
            if not isinstance(value, str) or value.lower() not in ("true", "false"):
                return None, f"{name} must be true or false"
            return value.lower() == "true", None
        if not isinstance(value, bool):
            return None, f"{name} must be a boolean"
        return value, None
    return Field(parse, required, default)


def date_value(required=True, default=_MISSING):
    """A date written as YYYY-MM-DD. Parsed into a datetime.date."""
    def parse(name, value, query):
        if isinstance(value, str) and _DATE_RE.fullmatch(value):
            try:
                return date.fromisoformat(value), None
            except ValueError:
                pass
        return None, f"{name} must be a date in YYYY-MM-DD format"
    return Field(parse, required, default)


# ---------------------------------------------------------------- list fields (JSON body only)
def id_list(non_empty=False, required=True, default=_MISSING):
    def parse(name, value, query):
        if not isinstance(value, list):
            return None, f"{name} must be an array"
        if non_empty and not value:
            return None, f"{name} must not be empty"
        for i, item in enumerate(value):
            if not _is_int(item) or not 1 <= item <= INT_MAX:
                return None, f"{name}[{i}] must be a positive integer"
        if len(set(value)) != len(value):
            return None, f"{name} must not contain duplicates"
        return value, None
    return Field(parse, required, default)


def string_list(item_max_length=None, non_empty=False, required=True, default=_MISSING):
    def parse(name, value, query):
        if not isinstance(value, list):
            return None, f"{name} must be an array"
        if non_empty and not value:
            return None, f"{name} must not be empty"
        items = []
        for i, item in enumerate(value):
            if not isinstance(item, str):
                return None, f"{name}[{i}] must be a string"
            item = item.strip()
            if not item:
                return None, f"{name}[{i}] must not be empty"
            if item_max_length is not None and len(item) > item_max_length:
                return None, f"{name}[{i}] must be at most {item_max_length} characters"
            items.append(item)
        if len(set(items)) != len(items):
            return None, f"{name} must not contain duplicates"
        return items, None
    return Field(parse, required, default)


def object_list(spec, non_empty=False, unique_key=None, required=True, default=_MISSING):
    """An array of objects, each checked against `spec`. `unique_key` names a field that must not repeat."""
    def parse(name, value, query):
        if not isinstance(value, list):
            return None, f"{name} must be an array"
        if non_empty and not value:
            return None, f"{name} must not be empty"
        items, seen = [], set()
        for i, item in enumerate(value):
            if not isinstance(item, dict):
                return None, f"{name}[{i}] must be an object"
            data, err = parse_object(item, spec, prefix=f"{name}[{i}].")
            if err:
                return None, err
            if unique_key:
                if data[unique_key] in seen:
                    return None, f"{name} must not contain the same {unique_key} twice"
                seen.add(data[unique_key])
            items.append(data)
        return items, None
    return Field(parse, required, default)


# ---------------------------------------------------------------- parsers
def parse_object(source, spec, query=False, prefix=""):
    """Check `source` (a dict or the query string) against `spec`. Returns (data, error)."""
    data = {}
    for key, field in spec.items():
        name = prefix + key
        value = source.get(key, _MISSING)
        if query and value == "":      # `?status=` is the same as leaving the parameter out
            value = _MISSING
        if value is _MISSING:
            if field.required:
                return None, f"{name} is required"
            if field.default is not _MISSING:
                data[key] = copy.deepcopy(field.default)
            continue
        value, err = field.parse(name, value, query)
        if err:
            return None, err
        data[key] = value
    return data, None


def parse_body(spec):
    """Read the JSON body, which must be an object, and check it against `spec`."""
    body = request.get_json(silent=True)
    if not isinstance(body, dict):
        return None, "Body must be a JSON object"
    return parse_object(body, spec)


def parse_query(spec):
    """Check the query string against `spec`."""
    return parse_object(request.args, spec, query=True)


def path_id(value, name="id"):
    """Check an ID taken from the URL path. Returns (int, error)."""
    if not _ID_RE.fullmatch(value) or not 1 <= int(value) <= INT_MAX:
        return None, f"{name} must be a positive integer"
    return int(value), None


def check_date_range(data, start="from", end="to"):
    """Returns an error message if both dates are present and the range is reversed."""
    if start in data and end in data and data[start] > data[end]:
        return "Invalid date range"
    return None
