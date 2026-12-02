from flask import Blueprint, jsonify, session

from controllers.validation import (
    id_list, identifier, object_list, parse_body, parse_query, path_id, quantity, string,
)
from utils import error_response

orders_bp = Blueprint('orders_bp', __name__, url_prefix='/api/orders')

EXAMPLE_ORDER = {
    "id": 101,
    "shift_id": 1,
    "employee_id": 1,
    "table_ids": [1, 2],
    "status": "DANG_PHUC_VU",
    "note": "Ít hành",
    "created_at": "2026-11-23T09:00:00+07:00",
    "items": [
        {"menu_item_id": 1, "quantity": 2, "unit_price": 55000},
        {"menu_item_id": 5, "quantity": 2, "unit_price": 5000},
    ],
}


@orders_bp.route('', methods=['GET'])
def get_orders():
    """
    List orders, optionally filtered by status
    """
    query, err = parse_query({
        "status": string(max_length=20, required=False),
    })
    if err:
        return error_response(err, 400)

    # TODO: call get_services().orders.list(query)
    return jsonify([EXAMPLE_ORDER]), 200


@orders_bp.route('', methods=['POST'])
def create_order():
    """
    Create an order. Side dishes are ordinary lines of items
    """
    data, err = parse_body({
        "shift_id": identifier(),
        "table_ids": id_list(non_empty=True),
        "note": string(max_length=255, allow_empty=True, required=False),
        "items": object_list({
            "menu_item_id": identifier(),
            "quantity": quantity(),
        }, non_empty=True, unique_key="menu_item_id"),
    })
    if err:
        return error_response(err, 400)

    # TODO: call get_services().orders.create(session.get("user_id"), data)
    #   400 if a side dish is not attached to another item of the order
    #   404 if the shift, a table or a menu item does not exist
    #   409 if the shift is closed, or a table already belongs to another order being served
    return jsonify(EXAMPLE_ORDER), 201


@orders_bp.route('/<order_id>', methods=['PATCH'])
def update_order(order_id):
    """
    Edit the note and the quantities of an order being served
    """
    order_id, err = path_id(order_id)
    if err:
        return error_response(err, 400)

    data, err = parse_body({
        "note": string(max_length=255, allow_empty=True, required=False),
        "items": object_list({
            "menu_item_id": identifier(),
            "quantity": quantity(),
        }, non_empty=True, unique_key="menu_item_id", required=False),
    })
    if err:
        return error_response(err, 400)
    if not data:
        return error_response("At least one of note or items is required", 400)

    # TODO: call get_services().orders.update(order_id, data)
    #   400 if an item is not a line of the order
    #   404 if the order does not exist
    #   409 if the order is already paid, or its shift is closed
    return jsonify({**EXAMPLE_ORDER, "id": order_id}), 200
