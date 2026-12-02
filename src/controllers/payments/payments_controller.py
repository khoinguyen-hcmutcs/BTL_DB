from flask import Blueprint, jsonify

from controllers.validation import check_date_range, date_value, parse_query, path_id
from utils import error_response

payments_bp = Blueprint('payments_bp', __name__, url_prefix='/api/payments')

EXAMPLE_PAYMENT = {
    "id": 501,
    "invoice_order_id": 101,
    "method_id": 2,
    "amount": 120000,
    "status": "THANH_CONG",
    "paid_at": "2026-11-23T09:15:00+07:00",
    "note": "Mã giao dịch 123456",
}


@payments_bp.route('', methods=['GET'])
def get_payments():
    """
    List the payment log, optionally between two dates (read-only)
    """
    query, err = parse_query({
        "from": date_value(required=False),
        "to": date_value(required=False),
    })
    if err:
        return error_response(err, 400)
    err = check_date_range(query)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().payments.list(query)
    return jsonify([EXAMPLE_PAYMENT]), 200


@payments_bp.route('/<payment_id>', methods=['GET'])
def get_payment(payment_id):
    """
    View one payment
    """
    payment_id, err = path_id(payment_id, "payment_id")
    if err:
        return error_response(err, 400)

    # TODO: call get_services().payments.get(payment_id)
    #   404 if the payment does not exist
    return jsonify({**EXAMPLE_PAYMENT, "id": payment_id}), 200
