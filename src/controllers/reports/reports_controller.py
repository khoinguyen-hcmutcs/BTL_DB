from flask import Blueprint, jsonify

from controllers.validation import check_date_range, date_value, identifier, parse_query
from utils import error_response

reports_bp = Blueprint('reports_bp', __name__, url_prefix='/api/reports')


@reports_bp.route('/shift-revenue', methods=['GET'])
def get_shift_revenue():
    """
    Revenue of one shift: the payments of the invoices of the orders in the shift
    """
    query, err = parse_query({
        "shift_id": identifier(),
    })
    if err:
        return error_response(err, 400)

    # TODO: call get_services().reports.shift_revenue(query["shift_id"])
    #   403 if the user is not a manager, 404 if the shift does not exist
    return jsonify({"shift_id": query["shift_id"], "revenue": 1850000}), 200


@reports_bp.route('/revenue', methods=['GET'])
def get_revenue():
    """
    Revenue by day within a date range
    """
    query, err = parse_query({
        "from": date_value(),
        "to": date_value(),
    })
    if err:
        return error_response(err, 400)
    err = check_date_range(query)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().reports.revenue(query["from"], query["to"])
    #   403 if the user is not a manager
    return jsonify([
        {"date": "2026-11-22", "revenue": 1350000},
        {"date": "2026-11-23", "revenue": 1850000},
    ]), 200
