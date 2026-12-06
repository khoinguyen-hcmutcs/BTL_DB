from flask import session

from repositories import menu_groups_repository
from repositories.auth_repository import get_employee_auth_by_id


class ServiceError(Exception):
    def __init__(self, message, status_code):
        super().__init__(message)
        self.message = message
        self.status_code = status_code


class MenuGroupsService:
    def _require_manager(self):
        employee_id = session.get("user_id")
        user = get_employee_auth_by_id(employee_id) if employee_id else None
        if not user or not user["is_manager"]:
            raise ServiceError("Permission denied", 403)

    def list(self):
        return menu_groups_repository.list_groups()

    def create(self, data):
        self._require_manager()
        return menu_groups_repository.create_group(data["name"])

    def update(self, group_id, data):
        self._require_manager()
        if not menu_groups_repository.get_group(group_id):
            raise ServiceError("Menu group not found", 404)
        return menu_groups_repository.update_group(group_id, data["name"])

    def delete(self, group_id):
        self._require_manager()
        menu_groups_repository.delete_group(group_id)
