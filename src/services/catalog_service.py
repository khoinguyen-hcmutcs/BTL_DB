from flask import session

from repositories import catalog_repository
from repositories.auth_repository import get_employee_auth_by_id


class CatalogError(Exception):
    def __init__(self, message, status_code):
        super().__init__(message)
        self.message = message
        self.status_code = status_code


def database_error(err, invalid_message):
    if err.code == 404:
        return err.message, 404
    if err.code in (409, 1451):
        return err.message, 409
    if err.code in (400, 1452):
        return invalid_message, 400
    return "Internal server error", 500


def _require_manager():
    employee_id = session.get("user_id")
    user = get_employee_auth_by_id(employee_id) if employee_id else None
    if not user or not user["is_manager"]:
        raise CatalogError("Permission denied", 403)


class AreasService:
    def list(self, query):
        return catalog_repository.list_areas(query.get("is_virtual"))

    def create(self, data):
        _require_manager()
        manager = get_employee_auth_by_id(data["manager_id"])
        if not manager or not manager["is_manager"]:
            raise CatalogError("Invalid area data", 400)
        return catalog_repository.create_area(data)

    def update(self, area_id, data):
        _require_manager()
        if not catalog_repository.get_area(area_id):
            raise CatalogError("Area not found", 404)
        manager = get_employee_auth_by_id(data["manager_id"])
        if not manager or not manager["is_manager"]:
            raise CatalogError("Invalid area data", 400)
        return catalog_repository.update_area(area_id, data)

    def delete(self, area_id):
        _require_manager()
        catalog_repository.delete_area(area_id)


class TablesService:
    def list(self, query):
        return catalog_repository.list_tables(query.get("area_id"))

    def create(self, data):
        _require_manager()
        return catalog_repository.create_table(data)

    def update(self, table_id, data):
        _require_manager()
        if not catalog_repository.get_table(table_id):
            raise CatalogError("Table not found", 404)
        return catalog_repository.update_table(table_id, data)

    def delete(self, table_id):
        _require_manager()
        catalog_repository.delete_table(table_id)


class MenuItemsService:
    def list(self, query):
        return catalog_repository.list_menu_items(query)

    def create(self, data):
        _require_manager()
        return catalog_repository.create_menu_item(data)

    def update(self, item_id, data):
        _require_manager()
        return catalog_repository.update_menu_item(item_id, data)

    def delete(self, item_id):
        _require_manager()
        catalog_repository.delete_menu_item(item_id)
