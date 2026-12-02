from flask import Blueprint, jsonify, session

from controllers.validation import money, parse_body, parse_query, path_id, string
from utils import error_response

shifts_bp = Blueprint('shifts_bp', __name__, url_prefix='/api/shifts')

EXAMPLE_SHIFT = {
    "id": 1,
    "employee_id": 1,
    "opened_at": "2026-11-23T08:00:00+07:00",
    "closed_at": None,
    "opening_cash": 200000,
    "status": "DANG_MO",
    "approved_by": None,
}


@shifts_bp.route('', methods=['GET'])
def get_shifts():
    """
    List shifts, optionally filtered by status (DANG_MO lists the open shifts)
    """
    query, err = parse_query({
        "status": string(max_length=20, required=False),
    })
    if err:
        return error_response(err, 400)

    # TODO: call get_services().shifts.list(query)
    return jsonify([EXAMPLE_SHIFT]), 200


@shifts_bp.route('', methods=['POST'])
def open_shift():
    """
    The logged-in employee opens a shift
    """
    data, err = parse_body({
        "opening_cash": money(),
    })
    if err:
        return error_response(err, 400)

    # TODO: call get_services().shifts.open(session.get("user_id"), data["opening_cash"])
    #   409 if the employee already has an open shift
    return jsonify(EXAMPLE_SHIFT), 201


@shifts_bp.route('/<shift_id>', methods=['GET'])
def get_shift(shift_id):
    """
    View one shift
    """
    shift_id, err = path_id(shift_id)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().shifts.get(shift_id)
    #   404 if the shift does not exist
    return jsonify({**EXAMPLE_SHIFT, "id": shift_id}), 200


@shifts_bp.route('/<shift_id>/close', methods=['POST'])
def close_shift(shift_id):
    """
    Close a shift
    """
    shift_id, err = path_id(shift_id)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().shifts.close(shift_id)
    #   404 if the shift does not exist, 409 if the shift cannot be closed
    return jsonify({
        "id": shift_id,
        "status": "DA_DONG",
        "closed_at": "2026-11-23T16:00:00+07:00",
        "approved_by": None,
    }), 200


@shifts_bp.route('/<shift_id>/approve', methods=['POST'])
def approve_shift(shift_id):
    """
    A manager approves a closed shift
    """
    shift_id, err = path_id(shift_id)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().shifts.approve(shift_id, session.get("user_id"))
    #   403 if the user is not a manager, 404 if the shift does not exist
    #   409 if the shift cannot be approved
    return jsonify({
        "id": shift_id,
        "status": "DA_DONG",
        "closed_at": "2026-11-23T16:00:00+07:00",
        "approved_by": 2,
    }), 200
