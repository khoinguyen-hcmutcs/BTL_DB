"""
Menu items (MON_AN). Add, edit, delete and search go through the stored procedures
them_mon, sua_mon, xoa_mon and tim_mon in schema.sql (assignment 2.1 and 2.3), which
also do the validation.

Rows are returned with the API field names:
{"id", "name", "price", "status", "group_ids", "is_side_dish", "side_item_ids"}.
"""
import json

from .db import call_procedure, transaction

_SELECT_ITEM = """
    SELECT m.MaMon      AS id,
           m.TenMon     AS name,
           m.GiaNiemYet AS price,
           m.TrangThai  AS status,
           m.LaMonKem   AS is_side_dish,
           (SELECT GROUP_CONCAT(g.MaNhom ORDER BY g.MaNhom)
              FROM NHOM_MON_MON_AN g WHERE g.MaMon = m.MaMon) AS group_ids,
           (SELECT GROUP_CONCAT(k.MaMonKem ORDER BY k.MaMonKem)
              FROM MON_AN_KEM k WHERE k.MaMonChinh = m.MaMon) AS side_item_ids
      FROM MON_AN m
"""


def _id_list(value):
    """'1,3' -> [1, 3]; None -> []"""
    return [int(x) for x in value.split(",")] if value else []


def _to_api(row):
    return {
        "id": row["id"],
        "name": row["name"],
        "price": int(row["price"]),
        "status": row["status"],
        "group_ids": _id_list(row["group_ids"]),
        "is_side_dish": bool(row["is_side_dish"]),
        "side_item_ids": _id_list(row["side_item_ids"]),
    }


def _get(cur, item_id):
    cur.execute(_SELECT_ITEM + " WHERE m.MaMon = %s", (item_id,))
    row = cur.fetchone()
    return _to_api(row) if row else None


def list_menu_items(search=None, group_id=None, status=None, is_side_dish=None, sort=None):
    """
    Search, filter and sort (procedure tim_mon). None = no filter.
    sort: name, -name, price, -price, id, -id ('-' = descending). 400 for any other value.
    """
    with transaction() as cur:
        rows = call_procedure(cur, "tim_mon", (search, group_id, status, is_side_dish, sort))
        return [_to_api(row) for row in rows]


def get_menu_item(item_id):
    """One menu item, or None if it does not exist."""
    with transaction() as cur:
        return _get(cur, item_id)


def create_menu_item(name, price, status, group_ids, is_side_dish=False, side_item_ids=()):
    """Add a menu item (procedure them_mon) and return it. 400 if the data is invalid."""
    with transaction() as cur:
        rows = call_procedure(cur, "them_mon", (
            name, price, status, json.dumps(list(group_ids)),
            is_side_dish, json.dumps(list(side_item_ids)),
        ))
        return _get(cur, rows[0]["id"])


def update_menu_item(item_id, name, price, status, group_ids, is_side_dish=False, side_item_ids=()):
    """
    Edit a menu item (procedure sua_mon) and return it. group_ids and side_item_ids
    replace the current lists. 404 if it does not exist, 400 if the data is invalid.
    """
    with transaction() as cur:
        call_procedure(cur, "sua_mon", (
            item_id, name, price, status, json.dumps(list(group_ids)),
            is_side_dish, json.dumps(list(side_item_ids)),
        ))
        return _get(cur, item_id)


def delete_menu_item(item_id):
    """Delete a menu item (procedure xoa_mon). 404 if it does not exist, 409 if an order uses it."""
    with transaction() as cur:
        call_procedure(cur, "xoa_mon", (item_id,))
