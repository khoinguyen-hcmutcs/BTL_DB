"""
Tables (BAN). Rows are returned with the API field names:
{"id", "name", "area_id", "status"}.
status is only read here: new tables start as 'TRONG' (column default) and the
order/payment flow is the one that changes it.
"""
from .db import InvalidDataError, NotFoundError, ConflictError, transaction

_SELECT_TABLE = """
    SELECT MaBan     AS id,
           TenBan    AS name,
           MaKV      AS area_id,
           TrangThai AS status
      FROM BAN
"""


def _get(cur, table_id):
    cur.execute(_SELECT_TABLE + " WHERE MaBan = %s", (table_id,))
    return cur.fetchone()


def _check_area(cur, area_id):
    # LOCK IN SHARE MODE: the area cannot be deleted while this table is being saved
    cur.execute("SELECT 1 FROM KHU_VUC WHERE MaKV = %s LOCK IN SHARE MODE", (area_id,))
    if cur.fetchone() is None:
        raise InvalidDataError("The area does not exist")


def list_tables(area_id=None):
    """All tables, or only the tables of one area."""
    with transaction() as cur:
        cur.execute(
            _SELECT_TABLE + " WHERE (%s IS NULL OR MaKV = %s) ORDER BY MaKV, MaBan",
            (area_id, area_id),
        )
        return list(cur.fetchall())


def get_table(table_id):
    """One table, or None if it does not exist."""
    with transaction() as cur:
        return _get(cur, table_id)


def create_table(name, area_id):
    """Add a table and return it. 400 if the area does not exist."""
    with transaction() as cur:
        _check_area(cur, area_id)
        cur.execute("INSERT INTO BAN (TenBan, MaKV) VALUES (%s, %s)", (name.strip(), area_id))
        return _get(cur, cur.lastrowid)


def update_table(table_id, name, area_id):
    """Edit a table (name and area) and return it. 404 if it does not exist, 400 if the area does not exist."""
    with transaction() as cur:
        cur.execute("SELECT 1 FROM BAN WHERE MaBan = %s FOR UPDATE", (table_id,))
        if cur.fetchone() is None:
            raise NotFoundError("Table not found")
        _check_area(cur, area_id)
        cur.execute(
            "UPDATE BAN SET TenBan = %s, MaKV = %s WHERE MaBan = %s",
            (name.strip(), area_id, table_id),
        )
        return _get(cur, table_id)


def delete_table(table_id):
    """Delete a table. 404 if it does not exist, 409 if it is referenced by orders."""
    with transaction() as cur:
        cur.execute("SELECT 1 FROM BAN WHERE MaBan = %s FOR UPDATE", (table_id,))
        if cur.fetchone() is None:
            raise NotFoundError("Table not found")
        cur.execute("SELECT 1 FROM DUNG_BAN WHERE MaBan = %s LIMIT 1", (table_id,))
        if cur.fetchone() is not None:
            raise ConflictError("Table is still in use")
        cur.execute("DELETE FROM BAN WHERE MaBan = %s", (table_id,))
