from flask import Blueprint, jsonify

from controllers.validation import (
    boolean, id_list, identifier, money, parse_body, parse_query, path_id, string,
)
from utils import error_response

menu_items_bp = Blueprint('menu_items_bp', __name__, url_prefix='/api/menu-items')

EXAMPLE_ITEM = {
    "id": 1,
    "name": "Phở bò tái",
    "price": 55000,
    "status": "DANG_BAN",
    "group_ids": [1],
    "is_side_dish": False,
    "side_item_ids": [5, 6],
}

# Create and update take the same body.
ITEM_BODY = {
    "name": string(max_length=150),
    "price": money(),
    "status": string(max_length=20),
    "group_ids": id_list(non_empty=True),
    "is_side_dish": boolean(required=False, default=False),
    "side_item_ids": id_list(required=False, default=[]),
}


@menu_items_bp.route('', methods=['GET'])
def get_menu_items():
    """
    List, search, filter and sort menu items. Use is_side_dish=false for the main menu
    """
    query, err = parse_query({
        "search": string(max_length=150, required=False),
        "group_id": identifier(required=False),
        "status": string(max_length=20, required=False),
        "is_side_dish": boolean(required=False),
        "sort": string(max_length=50, required=False),  # TODO: whitelist the sortable fields
    })
    if err:
        return error_response(err, 400)

    # TODO: call get_services().menu_items.list(query)
    return jsonify([EXAMPLE_ITEM]), 200


@menu_items_bp.route('', methods=['POST'])
def create_menu_item():
    """
    Add a menu item
    """
    data, err = parse_body(ITEM_BODY)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().menu_items.create(data)
    #   400 if a group or a side dish does not exist, or a side_item_ids entry is not a side dish
    #   403 if the user is not a manager
    return jsonify({**EXAMPLE_ITEM, "group_ids": [1, 3]}), 201


@menu_items_bp.route('/<item_id>', methods=['PATCH'])
def update_menu_item(item_id):
    """
    Edit a menu item
    """
    item_id, err = path_id(item_id)
    if err:
        return error_response(err, 400)

    data, err = parse_body(ITEM_BODY)
    if err:
        return error_response(err, 400)
    if item_id in data["side_item_ids"]:
        return error_response("An item cannot be its own side dish", 400)

    # TODO: call get_services().menu_items.update(item_id, data)
    #   400 if a group or a side dish does not exist, or a side_item_ids entry is not a side dish
    #   403 if the user is not a manager, 404 if the menu item does not exist
    return jsonify({**EXAMPLE_ITEM, "id": item_id, "group_ids": [1, 3]}), 200


@menu_items_bp.route('/<item_id>', methods=['DELETE'])
def delete_menu_item(item_id):
    """
    Delete a menu item
    """
    item_id, err = path_id(item_id)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().menu_items.delete(item_id)
    #   403 if the user is not a manager, 404 if the menu item does not exist
    #   409 if the item is used by an order
    return "", 204
