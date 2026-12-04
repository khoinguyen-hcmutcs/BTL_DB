import pymysql
from .db import get_connection, _chuyen_loi

def get_employee_auth_by_id(employee_id: int) -> dict | None:
    """Fetch employee infos by MaNV"""
    sql = """
        SELECT
            nv.MaNV,
            nv.Ho,
            nv.Ten,
            nv.MatKhauHash,
            (ql.MaNV IS NOT NULL) AS is_manager
        FROM NHAN_VIEN nv
        LEFT JOIN QUAN_LY ql ON nv.MaNV = ql.MaNV
        WHERE nv.MaNV = %s
    """

    try:
        conn = get_connection()
    except pymysql.MySQLError as err:
        raise _chuyen_loi(err) from err

    try:
        with conn.cursor() as cur:
            cur.execute(sql, (employee_id,))
            return cur.fetchone()
    except pymysql.MySQLError as err:
        raise _chuyen_loi(err) from err
    finally:
        conn.close()