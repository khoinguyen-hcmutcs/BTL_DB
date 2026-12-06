from flask import Blueprint, jsonify

from controllers.validation import (
    boolean, id_list, identifier, money, parse_body, parse_query, path_id, string,
)
from repositories.db import RepositoryError
from services import get_services
from services.catalog_service import CatalogError, database_error
from utils import error_response

menu_items_bp = Blueprint('menu_items_bp', __name__, url_prefix='/api/menu-items')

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

    try:
        # TODO: call get_services().menu_items.list(query)
        return jsonify(get_services().menu_items.list(query)), 200
    except RepositoryError as err:
        message, status = database_error(err, "Invalid menu item query")
        return error_response(message, status)


@menu_items_bp.route('', methods=['POST'])
def create_menu_item():
    """
    Add a menu item
    """
    data, err = parse_body(ITEM_BODY)
    if err:
        return error_response(err, 400)

    try:
        # TODO: call get_services().menu_items.create(data)
        #   400 if a group or a side dish does not exist, or a side_item_ids entry is not a side dish
        #   403 if the user is not a manager
        item = get_services().menu_items.create(data)
        return jsonify(item), 201
    except CatalogError as err:
        return error_response(err.message, err.status_code)
    except RepositoryError as err:
        message, status = database_error(err, "Invalid menu item data")
        return error_response(message, status)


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

    try:
        # TODO: call get_services().menu_items.update(item_id, data)
        #   400 if a group or a side dish does not exist, or a side_item_ids entry is not a side dish
        #   403 if the user is not a manager, 404 if the menu item does not exist
        item = get_services().menu_items.update(item_id, data)
        return jsonify(item), 200
    except CatalogError as err:
        return error_response(err.message, err.status_code)
    except RepositoryError as err:
        message, status = database_error(err, "Invalid menu item data")
        return error_response(message, status)


@menu_items_bp.route('/<item_id>', methods=['DELETE'])
def delete_menu_item(item_id):
    """
    Delete a menu item
    """
    item_id, err = path_id(item_id)
    if err:
        return error_response(err, 400)

    try:
        # TODO: call get_services().menu_items.delete(item_id)
        #   403 if the user is not a manager, 404 if the menu item does not exist
        #   409 if the item is used by an order
        get_services().menu_items.delete(item_id)
        return "", 204
    except CatalogError as err:
        return error_response(err.message, err.status_code)
    except RepositoryError as err:
        message, status = database_error(err, "Invalid menu item data")
        return error_response(message, status)
