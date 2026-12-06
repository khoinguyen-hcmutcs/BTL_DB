"""Database operations for areas, tables, and menu items."""

import pymysql

from .db import RepositoryError, _chuyen_loi, get_connection, run_query


def _transaction(operation):
    try:
        conn = get_connection()
    except pymysql.MySQLError as err:
        raise _chuyen_loi(err) from err
    try:
        with conn.cursor() as cur:
            result = operation(cur)
        conn.commit()
        return result
    except RepositoryError:
        conn.rollback()
        raise
    except pymysql.MySQLError as err:
        conn.rollback()
        raise _chuyen_loi(err) from err
    finally:
        conn.close()


def list_areas(is_virtual=None):
    sql = """SELECT a.MaKV AS id, a.TenKhuVuc AS name, a.MaQuanLy AS manager_id,
                    a.LaAo AS is_virtual, COUNT(b.MaBan) AS table_count
             FROM KHU_VUC a LEFT JOIN BAN b ON b.MaKV = a.MaKV"""
    args = ()
    if is_virtual is not None:
        sql += " WHERE a.LaAo = %s"
        args = (is_virtual,)
    sql += " GROUP BY a.MaKV ORDER BY a.MaKV"
    rows = run_query(sql, args)
    for row in rows:
        row["is_virtual"] = bool(row["is_virtual"])
    return rows


def get_area(area_id):
    area = run_query(
        """SELECT a.MaKV AS id, a.TenKhuVuc AS name, a.MaQuanLy AS manager_id,
                  a.LaAo AS is_virtual, COUNT(b.MaBan) AS table_count
           FROM KHU_VUC a LEFT JOIN BAN b ON b.MaKV = a.MaKV
           WHERE a.MaKV = %s GROUP BY a.MaKV""",
        (area_id,), fetch="one",
    )
    if area is not None:
        area["is_virtual"] = bool(area["is_virtual"])
    return area


def create_area(data):
    area_id = run_query(
        "INSERT INTO KHU_VUC (TenKhuVuc, MaQuanLy, LaAo) VALUES (%s, %s, %s)",
        (data["name"], data["manager_id"], data["is_virtual"]), fetch="lastrowid", commit=True,
    )
    return get_area(area_id)


def update_area(area_id, data):
    run_query(
        "UPDATE KHU_VUC SET TenKhuVuc = %s, MaQuanLy = %s, LaAo = %s WHERE MaKV = %s",
        (data["name"], data["manager_id"], data["is_virtual"], area_id), commit=True,
    )
    return get_area(area_id)


def delete_area(area_id):
    def operation(cur):
        cur.execute("SELECT MaKV FROM KHU_VUC WHERE MaKV = %s FOR UPDATE", (area_id,))
        if cur.fetchone() is None:
            raise RepositoryError("Area not found", 404)
        cur.execute("SELECT 1 FROM BAN WHERE MaKV = %s LIMIT 1", (area_id,))
        if cur.fetchone() is not None:
            raise RepositoryError("Area still has tables", 409)
        cur.execute("DELETE FROM KHU_VUC WHERE MaKV = %s", (area_id,))
    _transaction(operation)


def list_tables(area_id=None):
    sql = "SELECT MaBan AS id, TenBan AS name, MaKV AS area_id, TrangThai AS status FROM BAN"
    args = ()
    if area_id is not None:
        sql += " WHERE MaKV = %s"
        args = (area_id,)
    return run_query(sql + " ORDER BY MaBan", args)


def get_table(table_id):
    return run_query(
        "SELECT MaBan AS id, TenBan AS name, MaKV AS area_id, TrangThai AS status FROM BAN WHERE MaBan = %s",
        (table_id,), fetch="one",
    )


def create_table(data):
    table_id = run_query(
        "INSERT INTO BAN (TenBan, MaKV) VALUES (%s, %s)",
        (data["name"], data["area_id"]), fetch="lastrowid", commit=True,
    )
    return get_table(table_id)


def update_table(table_id, data):
    run_query(
        "UPDATE BAN SET TenBan = %s, MaKV = %s WHERE MaBan = %s",
        (data["name"], data["area_id"], table_id), commit=True,
    )
    return get_table(table_id)


def delete_table(table_id):
    def operation(cur):
        cur.execute("SELECT MaBan FROM BAN WHERE MaBan = %s FOR UPDATE", (table_id,))
        if cur.fetchone() is None:
            raise RepositoryError("Table not found", 404)
        cur.execute("SELECT 1 FROM DUNG_BAN WHERE MaBan = %s LIMIT 1", (table_id,))
        if cur.fetchone() is not None:
            raise RepositoryError("Table is still in use", 409)
        cur.execute("DELETE FROM BAN WHERE MaBan = %s", (table_id,))
    _transaction(operation)


def _menu_item(cur, item_id):
    cur.execute(
        """SELECT MaMon AS id, TenMon AS name, GiaNiemYet AS price,
                  TrangThai AS status, LaMonKem AS is_side_dish
           FROM MON_AN WHERE MaMon = %s""",
        (item_id,),
    )
    item = cur.fetchone()
    if item is None:
        return None
    cur.execute("SELECT MaNhom FROM NHOM_MON_MON_AN WHERE MaMon = %s ORDER BY MaNhom", (item_id,))
    item["group_ids"] = [row["MaNhom"] for row in cur.fetchall()]
    cur.execute("SELECT MaMonKem FROM MON_AN_KEM WHERE MaMonChinh = %s ORDER BY MaMonKem", (item_id,))
    item["side_item_ids"] = [row["MaMonKem"] for row in cur.fetchall()]
    item["is_side_dish"] = bool(item["is_side_dish"])
    return item


def get_menu_item(item_id):
    return _transaction(lambda cur: _menu_item(cur, item_id))


def list_menu_items(filters):
    sql = """SELECT m.MaMon AS id, m.TenMon AS name, m.GiaNiemYet AS price,
                    m.TrangThai AS status, m.LaMonKem AS is_side_dish
             FROM MON_AN m WHERE 1 = 1"""
    args = []
    if "search" in filters:
        sql += " AND m.TenMon LIKE %s"
        args.append(f"%{filters['search']}%")
    if "status" in filters:
        sql += " AND m.TrangThai = %s"
        args.append(filters["status"])
    if "is_side_dish" in filters:
        sql += " AND m.LaMonKem = %s"
        args.append(filters["is_side_dish"])
    if "group_id" in filters:
        sql += " AND EXISTS (SELECT 1 FROM NHOM_MON_MON_AN ng WHERE ng.MaMon = m.MaMon AND ng.MaNhom = %s)"
        args.append(filters["group_id"])
    sort_fields = {"id": "m.MaMon", "name": "m.TenMon", "price": "m.GiaNiemYet", "status": "m.TrangThai"}
    sort = filters.get("sort", "id")
    if sort not in sort_fields:
        raise RepositoryError("sort must be one of: id, name, price, status", 400)
    sql += f" ORDER BY {sort_fields[sort]}, m.MaMon"

    try:
        conn = get_connection()
    except pymysql.MySQLError as err:
        raise _chuyen_loi(err) from err
    try:
        with conn.cursor() as cur:
            cur.execute(sql, tuple(args))
            items = list(cur.fetchall())
            for item in items:
                item_id = item["id"]
                cur.execute("SELECT MaNhom FROM NHOM_MON_MON_AN WHERE MaMon = %s ORDER BY MaNhom", (item_id,))
                item["group_ids"] = [row["MaNhom"] for row in cur.fetchall()]
                cur.execute("SELECT MaMonKem FROM MON_AN_KEM WHERE MaMonChinh = %s ORDER BY MaMonKem", (item_id,))
                item["side_item_ids"] = [row["MaMonKem"] for row in cur.fetchall()]
                item["is_side_dish"] = bool(item["is_side_dish"])
            return items
    except pymysql.MySQLError as err:
        raise _chuyen_loi(err) from err
    finally:
        conn.close()


def _validate_menu_links(cur, item_id, data):
    group_ids = data["group_ids"]
    placeholders = ",".join(["%s"] * len(group_ids))
    cur.execute(f"SELECT MaNhom FROM NHOM_MON WHERE MaNhom IN ({placeholders})", tuple(group_ids))
    if len(cur.fetchall()) != len(group_ids):
        raise RepositoryError("Invalid menu item data: unknown group", 400)

    side_ids = data["side_item_ids"]
    if item_id in side_ids:
        raise RepositoryError("An item cannot be its own side dish", 400)
    if side_ids:
        placeholders = ",".join(["%s"] * len(side_ids))
        cur.execute(
            f"SELECT MaMon FROM MON_AN WHERE LaMonKem = TRUE AND MaMon IN ({placeholders})",
            tuple(side_ids),
        )
        if len(cur.fetchall()) != len(side_ids):
            raise RepositoryError("Invalid menu item data: side items must exist and be side dishes", 400)


def _save_menu_item(item_id, data):
    def operation(cur):
        if item_id is not None:
            cur.execute("SELECT MaMon FROM MON_AN WHERE MaMon = %s FOR UPDATE", (item_id,))
            if cur.fetchone() is None:
                raise RepositoryError("Menu item not found", 404)
        _validate_menu_links(cur, item_id, data)
        if item_id is None:
            cur.execute(
                "INSERT INTO MON_AN (TenMon, GiaNiemYet, TrangThai, LaMonKem) VALUES (%s, %s, %s, %s)",
                (data["name"], data["price"], data["status"], data["is_side_dish"]),
            )
            saved_id = cur.lastrowid
        else:
            saved_id = item_id
            if not data["is_side_dish"]:
                cur.execute("SELECT 1 FROM MON_AN_KEM WHERE MaMonKem = %s LIMIT 1", (item_id,))
                if cur.fetchone() is not None:
                    raise RepositoryError("Invalid menu item data: item is offered as a side dish", 400)
            cur.execute(
                "UPDATE MON_AN SET TenMon = %s, GiaNiemYet = %s, TrangThai = %s, LaMonKem = %s WHERE MaMon = %s",
                (data["name"], data["price"], data["status"], data["is_side_dish"], item_id),
            )
            cur.execute("DELETE FROM NHOM_MON_MON_AN WHERE MaMon = %s", (item_id,))
            cur.execute("DELETE FROM MON_AN_KEM WHERE MaMonChinh = %s", (item_id,))
        cur.executemany(
            "INSERT INTO NHOM_MON_MON_AN (MaNhom, MaMon) VALUES (%s, %s)",
            [(group_id, saved_id) for group_id in data["group_ids"]],
        )
        if data["side_item_ids"]:
            cur.executemany(
                "INSERT INTO MON_AN_KEM (MaMonChinh, MaMonKem) VALUES (%s, %s)",
                [(saved_id, side_id) for side_id in data["side_item_ids"]],
            )
        return _menu_item(cur, saved_id)
    return _transaction(operation)


def create_menu_item(data):
    return _save_menu_item(None, data)


def update_menu_item(item_id, data):
    return _save_menu_item(item_id, data)


def delete_menu_item(item_id):
    def operation(cur):
        cur.execute("SELECT MaMon FROM MON_AN WHERE MaMon = %s FOR UPDATE", (item_id,))
        if cur.fetchone() is None:
            raise RepositoryError("Menu item not found", 404)
        cur.execute("SELECT 1 FROM DON_HANG_MON_AN WHERE MaMon = %s LIMIT 1", (item_id,))
        if cur.fetchone() is not None:
            raise RepositoryError("Menu item is still in use", 409)
        cur.execute("DELETE FROM MON_AN WHERE MaMon = %s", (item_id,))
    _transaction(operation)
