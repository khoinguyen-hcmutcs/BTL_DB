"""
Database access shared by all repositories (PyMySQL).

Connection settings default to docker-compose.yml (root, no password, port 3306,
database restaurant_db). They can be overridden in a .env file:

    DB_HOST=127.0.0.1
    DB_PORT=3306
    DB_USER=root
    DB_PASSWORD=
    DB_NAME=restaurant_db

Errors
------
Repositories raise a RepositoryError subclass. Each one carries the HTTP status the
API docs use for that case, so a service can turn it into a response directly:

    try:
        area = areas_repository.create_area(**data)
    except RepositoryError as e:
        return None, (e.message, e.status)

- InvalidDataError -> 400   (bad data, unknown manager, area, group, side dish...)
- NotFoundError    -> 404   (the row does not exist)
- ConflictError    -> 409   (the row is still in use and cannot be deleted)
- RepositoryError  -> 500   (anything else, e.g. MySQL is not running)

Stored procedures report these cases with SIGNAL ... SET MYSQL_ERRNO = 32400 / 32404 / 32409.
"""
from contextlib import contextmanager
import os

import pymysql
from dotenv import load_dotenv

load_dotenv()

DB_CONFIG = {
    "host": os.getenv("DB_HOST", "127.0.0.1"),
    "port": int(os.getenv("DB_PORT", "3306")),
    "user": os.getenv("DB_USER", "root"),
    "password": os.getenv("DB_PASSWORD", ""),
    "database": os.getenv("DB_NAME", "restaurant_db"),
    "charset": "utf8mb4",
    "cursorclass": pymysql.cursors.DictCursor,
    "autocommit": False,
}


class RepositoryError(Exception):
    """Base error. `message` is safe to show to the user, `status` is the HTTP status."""
    status = 500

    def __init__(self, message, detail=None):
        super().__init__(message)
        self.message = message
        self.detail = detail    # original MySQL error, for debugging


class InvalidDataError(RepositoryError):
    status = 400


class NotFoundError(RepositoryError):
    status = 404


class ConflictError(RepositoryError):
    status = 409


# MYSQL_ERRNO set by our procedures -> error class
_PROCEDURE_ERRORS = {
    32400: InvalidDataError,
    32404: NotFoundError,
    32409: ConflictError,
}

# Common MySQL errors that mean the data is invalid
_MYSQL_INVALID_DATA = {
    1048: "A required value is missing",
    1062: "Duplicate value",
    1264: "A value is out of range",
    1366: "A value has the wrong type",
    1406: "A value is too long",
    1452: "A referenced row does not exist",
    3819: "A value breaks a CHECK constraint",
}


def _to_repository_error(err):
    code = err.args[0] if err.args else None
    detail = err.args[1] if len(err.args) > 1 else str(err)

    if code in _PROCEDURE_ERRORS:
        return _PROCEDURE_ERRORS[code](detail, detail)
    if code in _MYSQL_INVALID_DATA:
        return InvalidDataError(_MYSQL_INVALID_DATA[code], detail)
    if code == 1451:
        return ConflictError("The row is still in use", detail)
    if code == 2003:
        return RepositoryError("Cannot connect to the database", detail)
    return RepositoryError("Internal server error", detail)


def get_connection():
    """Open a new connection. Prefer `transaction()`."""
    try:
        return pymysql.connect(**DB_CONFIG)
    except pymysql.MySQLError as err:
        raise _to_repository_error(err) from err


@contextmanager
def transaction():
    """
    Give a cursor inside one transaction: commit at the end, rollback on any error.
    MySQL errors are turned into RepositoryError.

        with transaction() as cur:
            cur.execute("SELECT ...", (value,))
            rows = cur.fetchall()
    """
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            yield cur
        conn.commit()
    except pymysql.MySQLError as err:
        conn.rollback()
        raise _to_repository_error(err) from err
    except BaseException:
        conn.rollback()
        raise
    finally:
        conn.close()


def call_procedure(cur, name, args=()):
    """Call a stored procedure and return the rows of its first result set ([] if none)."""
    cur.callproc(name, args)
    rows = list(cur.fetchall())
    while cur.nextset():    # read the remaining result sets so the connection stays usable
        pass
    return rows
