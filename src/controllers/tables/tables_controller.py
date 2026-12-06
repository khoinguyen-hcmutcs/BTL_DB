from flask import Blueprint, jsonify

from controllers.validation import identifier, parse_body, parse_query, path_id, string
from repositories.db import RepositoryError
from services import get_services
from services.catalog_service import CatalogError, database_error
from utils import error_response

tables_bp = Blueprint('tables_bp', __name__, url_prefix='/api/tables')

# Create and update take the same body. The status is derived by the system and cannot be set.
TABLE_BODY = {
    "name": string(max_length=50),
    "area_id": identifier(),
}


@tables_bp.route('', methods=['GET'])
def get_tables():
    """
    List tables, optionally only the tables of one area
    """
    query, err = parse_query({
        "area_id": identifier(required=False),
    })
    if err:
        return error_response(err, 400)

    try:
        # TODO: call get_services().tables.list(query)
        return jsonify(get_services().tables.list(query)), 200
    except RepositoryError as err:
        message, status = database_error(err, "Invalid table data")
        return error_response(message, status)


@tables_bp.route('', methods=['POST'])
def create_table():
    """
    Add a table
    """
    data, err = parse_body(TABLE_BODY)
    if err:
        return error_response(err, 400)

    try:
        # TODO: call get_services().tables.create(data)
        #   400 if the area does not exist
        #   403 if the user is not a manager
        table = get_services().tables.create(data)
        return jsonify(table), 201
    except CatalogError as err:
        return error_response(err.message, err.status_code)
    except RepositoryError as err:
        message, status = database_error(err, "Invalid table data")
        return error_response(message, status)


@tables_bp.route('/<table_id>', methods=['PATCH'])
def update_table(table_id):
    """
    Edit a table, including the area it belongs to
    """
    table_id, err = path_id(table_id)
    if err:
        return error_response(err, 400)

    data, err = parse_body(TABLE_BODY)
    if err:
        return error_response(err, 400)

    try:
        # TODO: call get_services().tables.update(table_id, data)
        #   400 if the area does not exist
        #   403 if the user is not a manager, 404 if the table does not exist
        table = get_services().tables.update(table_id, data)
        return jsonify(table), 200
    except CatalogError as err:
        return error_response(err.message, err.status_code)
    except RepositoryError as err:
        message, status = database_error(err, "Invalid table data")
        return error_response(message, status)


@tables_bp.route('/<table_id>', methods=['DELETE'])
def delete_table(table_id):
    """
    Delete a table
    """
    table_id, err = path_id(table_id)
    if err:
        return error_response(err, 400)

    try:
        # TODO: call get_services().tables.delete(table_id)
        #   403 if the user is not a manager, 404 if the table does not exist
        #   409 if the table is referenced by orders
        get_services().tables.delete(table_id)
        return "", 204
    except CatalogError as err:
        return error_response(err.message, err.status_code)
    except RepositoryError as err:
        message, status = database_error(err, "Invalid table data")
        return error_response(message, status)
