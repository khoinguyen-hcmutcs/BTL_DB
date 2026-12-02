from flask import Blueprint, jsonify

managers_bp = Blueprint('managers_bp', __name__, url_prefix='/api/managers')


@managers_bp.route('', methods=['GET'])
def get_managers():
    """
    List managers to choose from, for example as the manager of an area
    """
    # TODO: call get_services().managers.list()
    return jsonify([
        {"id": 2, "last_name": "Trần Thị", "first_name": "Bình", "management_level": "Quản lý ca"},
    ]), 200
