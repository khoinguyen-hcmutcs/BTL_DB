from .db import run_query


def list_groups():
    return run_query(
        "SELECT MaNhom AS id, TenNhom AS name FROM NHOM_MON ORDER BY MaNhom"
    )


def create_group(name):
    group_id = run_query(
        "INSERT INTO NHOM_MON (TenNhom) VALUES (%s)", (name,), fetch="lastrowid", commit=True
    )
    return {"id": group_id, "name": name}


def get_group(group_id):
    return run_query(
        "SELECT MaNhom AS id, TenNhom AS name FROM NHOM_MON WHERE MaNhom = %s",
        (group_id,), fetch="one",
    )


def update_group(group_id, name):
    run_query("UPDATE NHOM_MON SET TenNhom = %s WHERE MaNhom = %s", (name, group_id), commit=True)
    return get_group(group_id)


def delete_group(group_id):
    """Delete a group unless it is the only group assigned to a menu item."""
    from pymysql import MySQLError
    from .db import RepositoryError, _chuyen_loi, get_connection

    try:
        conn = get_connection()
    except MySQLError as err:
        raise _chuyen_loi(err) from err

    try:
        with conn.cursor() as cur:
            cur.execute("SELECT MaNhom FROM NHOM_MON WHERE MaNhom = %s FOR UPDATE", (group_id,))
            if cur.fetchone() is None:
                raise RepositoryError("Menu group not found", 404)
            cur.execute(
                """SELECT 1 FROM NHOM_MON_MON_AN current_group
                   WHERE current_group.MaNhom = %s
                     AND NOT EXISTS (
                       SELECT 1 FROM NHOM_MON_MON_AN other_group
                       WHERE other_group.MaMon = current_group.MaMon
                         AND other_group.MaNhom <> current_group.MaNhom
                     ) LIMIT 1""",
                (group_id,),
            )
            if cur.fetchone() is not None:
                raise RepositoryError("Menu group is still in use", 409)
            cur.execute("DELETE FROM NHOM_MON WHERE MaNhom = %s", (group_id,))
        conn.commit()
    except RepositoryError:
        conn.rollback()
        raise
    except MySQLError as err:
        conn.rollback()
        raise _chuyen_loi(err) from err
    finally:
        conn.close()
