from flask import Blueprint, jsonify

from controllers.validation import boolean, identifier, parse_body, parse_query, path_id, string
from utils import error_response

areas_bp = Blueprint('areas_bp', __name__, url_prefix='/api/areas')

EXAMPLE_AREA = {
    "id": 1,
    "name": "Tầng trệt",
    "manager_id": 2,
    "is_virtual": False,
    "table_count": 10,
}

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

    # TODO: call get_services().areas.list(query)
    return jsonify([EXAMPLE_AREA]), 200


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
    return jsonify({**EXAMPLE_AREA, "table_count": 0}), 201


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

    # TODO: call get_services().areas.update(area_id, data)
    #   400 if manager_id is not a manager
    #   403 if the user is not a manager, 404 if the area does not exist
    return jsonify({**EXAMPLE_AREA, "id": area_id}), 200


@areas_bp.route('/<area_id>', methods=['DELETE'])
def delete_area(area_id):
    """
    Delete an area
    """
    area_id, err = path_id(area_id)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().areas.delete(area_id)
    #   403 if the user is not a manager, 404 if the area does not exist
    #   409 if the area still has tables
    return "", 204
