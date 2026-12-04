from flask import Blueprint, jsonify, session

from controllers.validation import PASSWORD_MAX_LENGTH, identifier, parse_body, string
from services import get_services
from utils import error_response

auth_bp = Blueprint('auth_bp', __name__, url_prefix='/api/auth/')

EXAMPLE_USER = {
    "employee_id": 1,
    "last_name": "Nguyễn Văn",
    "first_name": "An",
    "role": "NHAN_VIEN",
}


@auth_bp.route('/login', methods=['POST'])
def login():
    """
    Log in with the employee ID and password, and return the user's info
    """
    data, err = parse_body({
        "employee_id": identifier(),
        "password": string(max_length=PASSWORD_MAX_LENGTH, strip=False),
    })
    if err:
        return error_response(err, 400)

    assert data is not None
    user, err = get_services().auth.login(data["employee_id"], data["password"])
    if err:
        return error_response(err, 401)     # 401: Unauthorized
    
    user = dict(EXAMPLE_USER)

    session["user_id"] = user["employee_id"]
    return jsonify(user), 200


@auth_bp.route('/me', methods=['GET'])
def get_current_user():
    """
    Return the info of the logged-in user
    """
    if "user_id" not in session:
        return error_response("Not logged in", 401)

    user, err = get_services().auth.get_user(session["user_id"])
    if err:
        session.clear()
        return error_response(err, 401)
    
    return jsonify(EXAMPLE_USER), 200


@auth_bp.route('/logout', methods=['POST'])
def logout():
    """
    Log out the current user and delete the session
    """
    session.clear()
    return "", 204
