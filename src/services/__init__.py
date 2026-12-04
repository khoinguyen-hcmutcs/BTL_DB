from .auth_service import AuthService


class Services:
    def __init__(self):
        self.auth = AuthService()


_services = Services()

def get_services() -> Services:
    return _services