"""Kết nối MySQL và gọi stored procedure bằng PyMySQL.

Thông tin kết nối mặc định khớp với docker-compose.yml (root, không mật khẩu,
cổng 3306, database restaurant_db). Có thể ghi đè bằng file .env:

    DB_HOST=127.0.0.1
    DB_PORT=3306
    DB_USER=root
    DB_PASSWORD=
    DB_NAME=restaurant_db
"""

import os

import pymysql
from dotenv import load_dotenv

load_dotenv()

DB_CONFIG = {
    "host": os.getenv("DB_HOST", "127.0.0.1"),
    "port": int(os.getenv("DB_PORT", "3306")),
    "user": os.getenv("DB_USER", "root"),
    "password": os.getenv("DB_PASSWORD", ""),
    "database": os.getenv("DB_NAME", "restaurant_db"),
    "charset": "utf8mb4",
    "cursorclass": pymysql.cursors.DictCursor,
    "autocommit": False,
}

# Thông báo cho các lỗi MySQL thường gặp (mã lỗi -> nội dung).
# Lỗi do thủ tục tự SIGNAL (mã 1644, SQLSTATE 45000) giữ nguyên thông báo
# mà thủ tục đã viết, vì thông báo đó đã chỉ rõ lỗi cụ thể.
_THONG_BAO_LOI = {
    1062: "Dữ liệu bị trùng khóa chính hoặc giá trị duy nhất",
    1264: "Giá trị vượt quá phạm vi cho phép của cột",
    1292: "Giá trị ngày giờ hoặc số không đúng định dạng",
    1305: "Thủ tục chưa được tạo trong database",
    1318: "Số lượng tham số truyền vào thủ tục không đúng",
    1366: "Giá trị không đúng kiểu dữ liệu của cột",
    1406: "Chuỗi nhập vào dài hơn độ dài cho phép của cột",
    1451: "Không thể xóa/sửa vì dữ liệu đang được bảng khác tham chiếu",
    1452: "Giá trị khóa ngoại không tồn tại ở bảng được tham chiếu",
    2003: "Không kết nối được tới MySQL (kiểm tra Docker đã chạy chưa)",
    3819: "Dữ liệu vi phạm ràng buộc CHECK",
}


# MYSQL_ERRNO do thủ tục tự SIGNAL -> mã HTTP
_MA_LOI_THU_TUC = {32400: 400, 32404: 404, 32409: 409}


class RepositoryError(Exception):
    """Lỗi trả về cho tầng ứng dụng.

    - message: thông báo để hiển thị cho người dùng
    - code: mã lỗi MySQL gốc (vd 1644 là lỗi do thủ tục SIGNAL)
    - detail: thông báo gốc của MySQL, dùng khi cần debug
    """

    def __init__(self, message, code=None, detail=None):
        super().__init__(message)
        self.message = message
        self.code = code
        self.detail = detail


def get_connection():
    """Mở một kết nối mới tới database."""
    return pymysql.connect(**DB_CONFIG)


def _chuyen_loi(err):
    """Đổi lỗi PyMySQL thành RepositoryError có thông báo dễ hiểu."""
    code = err.args[0] if err.args else None
    detail = err.args[1] if len(err.args) > 1 else str(err)

    if code == 1644:  # SIGNAL SQLSTATE '45000' trong thủ tục / trigger
        return RepositoryError(detail, code, detail)

    # Thủ tục trong schema.sql SIGNAL với MYSQL_ERRNO 32400 / 32404 / 32409.
    # Đổi sang code 400 / 404 / 409 để database_error() ở service trả đúng mã HTTP.
    if code in _MA_LOI_THU_TUC:
        return RepositoryError(detail, _MA_LOI_THU_TUC[code], detail)

    message = _THONG_BAO_LOI.get(code, "Lỗi database")
    return RepositoryError(f"{message}: {detail}", code, detail)


def call_procedure(name, args=()):
    """Gọi stored procedure `name` với danh sách tham số `args`.

    Trả về list các dòng (dict) của result set đầu tiên, hoặc [] nếu
    thủ tục không SELECT gì. Thành công thì commit, lỗi thì rollback và
    ném RepositoryError.
    """
    try:
        conn = get_connection()
    except pymysql.MySQLError as err:
        raise _chuyen_loi(err) from err

    try:
        with conn.cursor() as cur:
            cur.callproc(name, args)
            rows = list(cur.fetchall())
            while cur.nextset():  # đọc hết các result set còn lại
                pass
        conn.commit()
        return rows
    except pymysql.MySQLError as err:
        conn.rollback()
        raise _chuyen_loi(err) from err
    finally:
        conn.close()


def run_query(sql, args=(), *, fetch="all", commit=False):
    """Run one parameterized query; `fetch` is all, one, lastrowid, or rowcount."""
    try:
        conn = get_connection()
    except pymysql.MySQLError as err:
        raise _chuyen_loi(err) from err

    try:
        with conn.cursor() as cur:
            cur.execute(sql, args)
            if fetch == "one":
                result = cur.fetchone()
            elif fetch == "lastrowid":
                result = cur.lastrowid
            elif fetch == "rowcount":
                result = cur.rowcount
            else:
                result = list(cur.fetchall())
        if commit:
            conn.commit()
        return result
    except pymysql.MySQLError as err:
        conn.rollback()
        raise _chuyen_loi(err) from err
    finally:
        conn.close()
