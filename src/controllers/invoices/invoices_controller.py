from flask import Blueprint, jsonify

from controllers.validation import identifier, money, parse_body, parse_query, path_id, string
from utils import error_response

invoices_bp = Blueprint('invoices_bp', __name__, url_prefix='/api/invoices')

EXAMPLE_INVOICE = {
    "order_id": 101,
    "created_at": "2026-11-23T09:10:00+07:00",
    "status": "CHUA_THANH_TOAN",
    "total": 120000,
    "payment_id": None,
}

EXAMPLE_PAYMENT = {
    "id": 501,
    "invoice_order_id": 101,
    "method_id": 2,
    "amount": 120000,
    "status": "THANH_CONG",
    "paid_at": "2026-11-23T09:15:00+07:00",
    "note": "Mã giao dịch 123456",
}


@invoices_bp.route('', methods=['GET'])
def get_invoices():
    """
    List invoices, optionally filtered by status
    """
    query, err = parse_query({
        "status": string(max_length=20, required=False),
    })
    if err:
        return error_response(err, 400)

    # TODO: call get_services().invoices.list(query)
    return jsonify([EXAMPLE_INVOICE]), 200


@invoices_bp.route('', methods=['POST'])
def create_invoice():
    """
    Create the invoice of an order
    """
    data, err = parse_body({
        "order_id": identifier(),
    })
    if err:
        return error_response(err, 400)

    # TODO: call get_services().invoices.create(data["order_id"])
    #   404 if the order does not exist, 409 if the order already has an invoice
    return jsonify({**EXAMPLE_INVOICE, "order_id": data["order_id"]}), 201


@invoices_bp.route('/<order_id>', methods=['GET'])
def get_invoice(order_id):
    """
    View the invoice of an order
    """
    order_id, err = path_id(order_id, "order_id")
    if err:
        return error_response(err, 400)

    # TODO: call get_services().invoices.get(order_id)
    #   404 if the order or the invoice does not exist
    return jsonify({**EXAMPLE_INVOICE, "order_id": order_id}), 200


@invoices_bp.route('/<order_id>/payments', methods=['POST'])
def pay_invoice(order_id):
    """
    Pay the invoice of an order. This creates the payment
    """
    order_id, err = path_id(order_id, "order_id")
    if err:
        return error_response(err, 400)

    data, err = parse_body({
        "method_id": identifier(),
        "amount": money(),
        "note": string(max_length=255, required=False),
    })
    if err:
        return error_response(err, 400)

    # TODO: call get_services().invoices.pay(order_id, data)
    #   404 if the order, the invoice or the payment method does not exist
    #   409 if the invoice is already paid, or its shift is closed
    return jsonify({**EXAMPLE_PAYMENT, "invoice_order_id": order_id}), 201
