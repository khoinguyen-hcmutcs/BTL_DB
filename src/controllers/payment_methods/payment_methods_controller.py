from flask import Blueprint, jsonify

payment_methods_bp = Blueprint('payment_methods_bp', __name__, url_prefix='/api/payment-methods')


@payment_methods_bp.route('', methods=['GET'])
def get_payment_methods():
    """
    List payment methods
    """
    # TODO: call get_services().payment_methods.list()
    return jsonify([
        {"id": 1, "name": "Tiền mặt", "is_online": False},
        {"id": 2, "name": "Chuyển khoản", "is_online": True},
    ]), 200
