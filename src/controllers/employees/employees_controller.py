from flask import Blueprint, jsonify

from controllers.validation import (
    PASSWORD_MAX_LENGTH, choice, date_value, parse_body, parse_query, path_id, string, string_list,
)
from utils import error_response

employees_bp = Blueprint('employees_bp', __name__, url_prefix='/api/employees')

ROLES = ("NHAN_VIEN", "QUAN_LY")

EXAMPLE_EMPLOYEE = {
    "id": 1,
    "last_name": "Nguyễn Văn",
    "first_name": "An",
    "hired_at": "2026-01-10",
    "phone_numbers": ["0901234567"],
    "role": "NHAN_VIEN",
    "management_level": None,
}


@employees_bp.route('', methods=['GET'])
def get_employees():
    """
    List, search and filter employees
    """
    query, err = parse_query({
        "search": string(max_length=100, required=False),
        "role": choice(ROLES, required=False),
    })
    if err:
        return error_response(err, 400)

    # TODO: call get_services().employees.list(query)
    return jsonify([EXAMPLE_EMPLOYEE]), 200


@employees_bp.route('/<employee_id>', methods=['GET'])
def get_employee(employee_id):
    """
    View one employee
    """
    employee_id, err = path_id(employee_id)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().employees.get(employee_id)
    #   404 if the employee does not exist
    return jsonify({**EXAMPLE_EMPLOYEE, "id": employee_id}), 200


@employees_bp.route('', methods=['POST'])
def create_employee():
    """
    Add an employee or a manager. The service hashes the password and assigns the ID
    """
    data, err = parse_body({
        "last_name": string(max_length=50),
        "first_name": string(max_length=50),
        "password": string(max_length=PASSWORD_MAX_LENGTH, strip=False),
        "hired_at": date_value(),
        "phone_numbers": string_list(item_max_length=15, required=False, default=[]),
        "role": choice(ROLES, required=False, default="NHAN_VIEN"),
        "management_level": string(max_length=50, required=False),
    })
    if err:
        return error_response(err, 400)
    if data["role"] == "QUAN_LY" and "management_level" not in data:
        return error_response("management_level is required for a manager", 400)
    if data["role"] != "QUAN_LY" and "management_level" in data:
        return error_response("management_level is only for a manager", 400)

    # TODO: call get_services().employees.create(data)
    #   403 if the user is not a manager
    return jsonify(EXAMPLE_EMPLOYEE), 201


@employees_bp.route('/<employee_id>', methods=['PATCH'])
def update_employee(employee_id):
    """
    Update an employee. Only the fields to change are sent. phone_numbers replaces the whole list
    """
    employee_id, err = path_id(employee_id)
    if err:
        return error_response(err, 400)

    data, err = parse_body({
        "last_name": string(max_length=50, required=False),
        "first_name": string(max_length=50, required=False),
        "hired_at": date_value(required=False),
        "phone_numbers": string_list(item_max_length=15, required=False),
        "role": choice(ROLES, required=False),
        "management_level": string(max_length=50, required=False),
    })
    if err:
        return error_response(err, 400)
    if not data:
        return error_response("At least one field is required", 400)
    if data.get("role") == "NHAN_VIEN" and "management_level" in data:
        return error_response("management_level is only for a manager", 400)

    # TODO: call get_services().employees.update(employee_id, data)
    #   400 if the employee becomes a manager without a management_level
    #   403 if the user is not a manager, 404 if the employee does not exist
    return jsonify({**EXAMPLE_EMPLOYEE, "id": employee_id}), 200


@employees_bp.route('/<employee_id>', methods=['DELETE'])
def delete_employee(employee_id):
    """
    Delete an employee
    """
    employee_id, err = path_id(employee_id)
    if err:
        return error_response(err, 400)

    # TODO: call get_services().employees.delete(employee_id)
    #   403 if the user is not a manager, 404 if the employee does not exist
    #   409 if the employee is still referenced by an order, a shift or an area
    return "", 204
