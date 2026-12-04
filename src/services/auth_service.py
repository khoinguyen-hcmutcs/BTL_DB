from werkzeug.security import check_password_hash
from repositories.auth_repository import get_employee_auth_by_id


class AuthService:
    """Handles employee login and session lookup"""

    @staticmethod
    def _format_user(row: dict) -> dict:
        return {
            "employee_id": row["MaNV"],
            "last_name": row["Ho"],
            "first_name": row["Ten"],
            "role": "QUAN_LY" if row["is_manager"] else "NHAN_VIEN",
        }

    def login(self, employee_id: int, password: str) -> tuple[dict | None, str | None]:
        """Verify emp credentials. Returns (user, error_msg)"""
        row = get_employee_auth_by_id(employee_id)
        if not row or not check_password_hash(row["MatKhauHash"], password):
            return None, "Invalid employee ID or password"
        return self._format_user(row), None

    def get_user(self, employee_id: int) -> tuple[dict | None, str | None]:
        """Fetch logged-in emp's info. Returns (user, error_msg)"""
        row = get_employee_auth_by_id(employee_id)
        if not row:
            return None, "Not logged in"
        return self._format_user(row), None