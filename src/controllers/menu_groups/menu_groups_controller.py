from flask import Blueprint, jsonify

from controllers.validation import parse_body, path_id, string
from utils import error_response

menu_groups_bp = Blueprint('menu_groups_bp', __name__, url_prefix='/api/menu-groups')

EXAMPLE_GROUP = {"id": 1, "name": "Món chính"}

# Create and update take the same body.
GROUP_BODY = {
    "name": string(max_length=100),
}


@menu_groups_bp.route('', methods=['GET'])
def get_menu_groups():
    """
    List menu groups
    """
    # TODO: call get_services().menu_groups.list()
    return jsonify([EXAMPLE_GROUP]), 200


@menu_groups_bp.route('', methods=['POST'])
def create_menu_group():
    """
    Add a menu group
    """
    data, err = parse_body(GROUP_BODY)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().menu_groups.create(data)
    #   403 if the user is not a manager
    return jsonify(EXAMPLE_GROUP), 201


@menu_groups_bp.route('/<group_id>', methods=['PATCH'])
def update_menu_group(group_id):
    """
    Rename a menu group
    """
    group_id, err = path_id(group_id)
    if err:
        return error_response(err, 400)

    data, err = parse_body(GROUP_BODY)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().menu_groups.update(group_id, data)
    #   403 if the user is not a manager, 404 if the menu group does not exist
    return jsonify({**EXAMPLE_GROUP, "id": group_id}), 200


@menu_groups_bp.route('/<group_id>', methods=['DELETE'])
def delete_menu_group(group_id):
    """
    Delete a menu group
    """
    group_id, err = path_id(group_id)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().menu_groups.delete(group_id)
    #   403 if the user is not a manager, 404 if the menu group does not exist
    #   409 if the group is the only group of at least one menu item
    return "", 204
