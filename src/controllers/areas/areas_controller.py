from flask import Blueprint, jsonify

from controllers.validation import boolean, identifier, parse_body, parse_query, path_id, string
from repositories.db import RepositoryError
from services import get_services
from services.catalog_service import CatalogError, database_error
from utils import error_response

areas_bp = Blueprint('areas_bp', __name__, url_prefix='/api/areas')

# Create and update take the same body.
AREA_BODY = {
    "name": string(max_length=100),
    "manager_id": identifier(),
    "is_virtual": boolean(required=False, default=False),
}


@areas_bp.route('', methods=['GET'])
def get_areas():
    """
    List areas, optionally only the real or only the virtual ones
    """
    query, err = parse_query({
        "is_virtual": boolean(required=False),
    })
    if err:
        return error_response(err, 400)

    # Todo: call get_services().menu.
    try:
        return jsonify(get_services().areas.list(query)), 200
    except RepositoryError as err:
        message, status = database_error(err, "Invalid area data")
        return error_response(message, status)


@areas_bp.route('', methods=['POST'])
def create_area():
    """
    Add an area
    """
    data, err = parse_body(AREA_BODY)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().areas.create(data)
    #   400 if manager_id is not a manager
    #   403 if the user is not a manager
    try:
        area = get_services().areas.create(data)
        return jsonify(area), 201
    except CatalogError as err:
        return error_response(err.message, err.status_code)
    except RepositoryError as err:
        message, status = database_error(err, "Invalid area data")
        return error_response(message, status)


@areas_bp.route('/<area_id>', methods=['PATCH'])
def update_area(area_id):
    """
    Edit an area
    """
    area_id, err = path_id(area_id)
    if err:
        return error_response(err, 400)

    data, err = parse_body(AREA_BODY)
    if err:
        return error_response(err, 400)

    try:
        # TODO: call get_services().areas.update(area_id, data)
        #   400 if manager_id is not a manager
        #   403 if the user is not a manager, 404 if the area does not exist
        area = get_services().areas.update(area_id, data)
        return jsonify(area), 200
    except CatalogError as err:
        return error_response(err.message, err.status_code)
    except RepositoryError as err:
        message, status = database_error(err, "Invalid area data")
        return error_response(message, status)


@areas_bp.route('/<area_id>', methods=['DELETE'])
def delete_area(area_id):
    """
    Delete an area
    """
    area_id, err = path_id(area_id)
    if err:
        return error_response(err, 400)

    try:
        # TODO: call get_services().areas.delete(area_id)
        #   403 if the user is not a manager, 404 if the area does not exist
        #   409 if the area still has tables
        get_services().areas.delete(area_id)
        return "", 204
    except CatalogError as err:
        return error_response(err.message, err.status_code)
    except RepositoryError as err:
        message, status = database_error(err, "Invalid area data")
        return error_response(message, status)
