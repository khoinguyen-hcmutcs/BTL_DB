from .auth_service import AuthService
from .catalog_service import AreasService, MenuItemsService, TablesService
from .menu_groups_service import MenuGroupsService


class Services:
    def __init__(self):
        self.auth = AuthService()
        self.areas = AreasService()
        self.tables = TablesService()
        self.menu_groups = MenuGroupsService()
        self.menu_items = MenuItemsService()


_services = Services()

def get_services() -> Services:
    return _services