"""Thêm / sửa / xóa món ăn (câu 2.1) bằng cách gọi stored procedure.

Mọi kiểm tra dữ liệu (rỗng, giá âm, trùng mã, nhóm không tồn tại,
món đã có trong đơn hàng...) nằm trong các thủ tục them_mon, sua_mon,
xoa_mon. Hàm Python chỉ truyền tham số và chuyển lỗi thành
RepositoryError để tầng web hiển thị.

Cách dùng:

    from src.repositories.mon_an_repository import them_mon, sua_mon, xoa_mon
    from src.repositories.db import RepositoryError

    try:
        them_mon(900, "Phở gà", 45000, "DANG_BAN", 1)
    except RepositoryError as e:
        print(e.message)
"""

from .db import call_procedure


def them_mon(ma_mon, ten_mon, gia_niem_yet, trang_thai, ma_nhom):
    """Thêm một món mới và gán món vào nhóm món `ma_nhom`.

    Gọi: CALL them_mon(p_ma, p_ten, p_gia, p_trangthai, p_nhom)
    """
    call_procedure("them_mon", (ma_mon, ten_mon, gia_niem_yet, trang_thai, ma_nhom))


def sua_mon(ma_mon, ten_mon, gia_niem_yet, trang_thai):
    """Cập nhật tên, giá niêm yết và trạng thái của món `ma_mon`.

    Gọi: CALL sua_mon(p_ma, p_ten, p_gia, p_trangthai)
    """
    call_procedure("sua_mon", (ma_mon, ten_mon, gia_niem_yet, trang_thai))


def xoa_mon(ma_mon):
    """Xóa món `ma_mon` (thủ tục chặn nếu món đã nằm trong đơn hàng
    hoặc đang được món khác tham chiếu).

    Gọi: CALL xoa_mon(p_ma)
    """
    call_procedure("xoa_mon", (ma_mon,))
