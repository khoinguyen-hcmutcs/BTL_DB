"""
Areas (KHU_VUC). Rows are returned with the API field names:
{"id", "name", "manager_id", "is_virtual", "table_count"}.
table_count is derived from BAN, not stored.
"""
from .db import InvalidDataError, NotFoundError, ConflictError, transaction

_SELECT_AREA = """
    SELECT k.MaKV       AS id,
           k.TenKhuVuc  AS name,
           k.MaQuanLy   AS manager_id,
           k.LaAo       AS is_virtual,
           COUNT(b.MaBan) AS table_count
      FROM KHU_VUC k
      LEFT JOIN BAN b ON b.MaKV = k.MaKV
"""


def _to_api(row):
    row["is_virtual"] = bool(row["is_virtual"])
    return row


def _get(cur, area_id):
    cur.execute(_SELECT_AREA + " WHERE k.MaKV = %s GROUP BY k.MaKV", (area_id,))
    row = cur.fetchone()
    return _to_api(row) if row else None


def _check_manager(cur, manager_id):
    cur.execute("SELECT 1 FROM QUAN_LY WHERE MaNV = %s", (manager_id,))
    if cur.fetchone() is None:
        raise InvalidDataError("manager_id is not a manager")


def list_areas(is_virtual=None):
    """All areas, or only the virtual (True) / real (False) ones."""
    with transaction() as cur:
        cur.execute(
            _SELECT_AREA + " WHERE (%s IS NULL OR k.LaAo = %s) GROUP BY k.MaKV ORDER BY k.MaKV",
            (is_virtual, is_virtual),
        )
        return [_to_api(row) for row in cur.fetchall()]


def get_area(area_id):
    """One area, or None if it does not exist."""
    with transaction() as cur:
        return _get(cur, area_id)


def create_area(name, manager_id, is_virtual=False):
    """Add an area and return it. 400 if manager_id is not a manager."""
    with transaction() as cur:
        _check_manager(cur, manager_id)
        cur.execute(
            "INSERT INTO KHU_VUC (TenKhuVuc, MaQuanLy, LaAo) VALUES (%s, %s, %s)",
            (name.strip(), manager_id, is_virtual),
        )
        return _get(cur, cur.lastrowid)


def update_area(area_id, name, manager_id, is_virtual=False):
    """Edit an area and return it. 404 if it does not exist, 400 if manager_id is not a manager."""
    with transaction() as cur:
        cur.execute("SELECT 1 FROM KHU_VUC WHERE MaKV = %s FOR UPDATE", (area_id,))
        if cur.fetchone() is None:
            raise NotFoundError("Area not found")
        _check_manager(cur, manager_id)
        cur.execute(
            "UPDATE KHU_VUC SET TenKhuVuc = %s, MaQuanLy = %s, LaAo = %s WHERE MaKV = %s",
            (name.strip(), manager_id, is_virtual, area_id),
        )
        return _get(cur, area_id)


def delete_area(area_id):
    """Delete an area. 404 if it does not exist, 409 if it still has tables."""
    with transaction() as cur:
        # Lock the area so no table can be added to it before the delete
        cur.execute("SELECT 1 FROM KHU_VUC WHERE MaKV = %s FOR UPDATE", (area_id,))
        if cur.fetchone() is None:
            raise NotFoundError("Area not found")
        cur.execute("SELECT 1 FROM BAN WHERE MaKV = %s LIMIT 1", (area_id,))
        if cur.fetchone() is not None:
            raise ConflictError("Area still has tables")
        cur.execute("DELETE FROM KHU_VUC WHERE MaKV = %s", (area_id,))
