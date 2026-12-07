SET NAMES utf8mb4;
USE restaurant_db;

-- password of every account: password123
SET @pw := 'scrypt:32768:8:1$XpBFgOpxVOkbg89X$c08696fcfbcc2518c740790bd27facbabbb8cd4cac2477e1070109761ca792c90f4980103eb2ed65699ce3b1ad3c029d1cdc7cf8a45f8e40ccea6c7a56819cfe';

INSERT INTO NHAN_VIEN (MaNV, Ho, Ten, MatKhauHash, NgayVaoLam) VALUES
  (1,  'Nguyễn Văn', 'Minh',  @pw, '2024-01-05'),
  (2,  'Trần Thị',   'Bình',  @pw, '2024-03-15'),
  (3,  'Lê Quốc',    'Hùng',  @pw, '2024-06-01'),
  (4,  'Phạm Thị',   'Lan',   @pw, '2024-09-10'),
  (5,  'Hoàng Văn',  'Dũng',  @pw, '2025-02-20'),
  (6,  'Võ Thị',     'Mai',   @pw, '2025-05-12'),
  (7,  'Đặng Quang', 'Huy',   @pw, '2025-09-01'),
  (8,  'Bùi Thanh',  'Tâm',   @pw, '2026-01-12'),
  (9,  'Ngô Minh',   'Châu',  @pw, '2026-03-03'),
  (10, 'Lý Gia',     'Bảo',   @pw, '2026-06-15');

INSERT INTO NHAN_VIEN_SDT (MaNV, SDT) VALUES
  (1,  '0901000001'),
  (1,  '0281234501'),
  (2,  '0901000002'),
  (2,  '0912000002'),
  (3,  '0901000003'),
  (4,  '0901000004'),
  (5,  '0901000005'),
  (6,  '0901000006'),
  (7,  '0901000007'),
  (7,  '0933000007'),
  (8,  '0901000008'),
  (9,  '0901000009'),
  (10, '0901000010');

INSERT INTO QUAN_LY (MaNV, CapQuanLy) VALUES
  (1, 'Chủ cửa hàng'),
  (2, 'Quản lý ca'),
  (3, 'Quản lý ca'),
  (4, 'Quản lý khu vực'),
  (5, 'Quản lý khu vực');

INSERT INTO KHU_VUC (MaKV, TenKhuVuc, MaQuanLy, LaAo) VALUES
  (1, 'Tầng trệt',           4, FALSE),
  (2, 'Tầng 1',              4, FALSE),
  (3, 'Tầng 2',              5, FALSE),
  (4, 'Sân thượng',          5, FALSE),
  (5, 'Online - Giao hàng',  1, TRUE),
  (6, 'Online - Mang về',    1, TRUE);

INSERT INTO BAN (MaBan, TenBan, TrangThai, MaKV) VALUES
  (1,  'Bàn 01',       'TRONG',         1),
  (2,  'Bàn 02',       'TRONG',         1),
  (3,  'Bàn 03',       'TRONG',         1),
  (4,  'Bàn 04',       'DANG_SU_DUNG',  1),
  (5,  'Bàn 05',       'TRONG',         2),
  (6,  'Bàn 06',       'TRONG',         2),
  (7,  'Bàn 07',       'DANG_SU_DUNG',  2),
  (8,  'Bàn 08',       'DANG_SU_DUNG',  2),
  (9,  'Bàn 09',       'TRONG',         3),
  (10, 'Bàn 10',       'TRONG',         3),
  (11, 'Bàn 11',       'TRONG',         4),
  (12, 'Bàn 12',       'TRONG',         4),
  (13, 'Online GH-01', 'DANG_SU_DUNG',  5),
  (14, 'Online GH-02', 'TRONG',         5),
  (15, 'Online MV-01', 'TRONG',         6);

INSERT INTO NHOM_MON (MaNhom, TenNhom) VALUES
  (1, 'Phở'),
  (2, 'Cơm'),
  (3, 'Bún'),
  (4, 'Đồ uống'),
  (5, 'Tráng miệng'),
  (6, 'Món kèm');

INSERT INTO MON_AN (MaMon, TenMon, GiaNiemYet, TrangThai, LaMonKem) VALUES
  (1,  'Phở bò tái',          55000, 'DANG_BAN',  FALSE),
  (2,  'Phở bò chín',         55000, 'DANG_BAN',  FALSE),
  (3,  'Bún bò Huế',          60000, 'DANG_BAN',  FALSE),
  (4,  'Cơm tấm sườn bì chả', 65000, 'DANG_BAN',  FALSE),
  (5,  'Cơm gà xối mỡ',       60000, 'DANG_BAN',  FALSE),
  (6,  'Bún chả',             58000, 'DANG_BAN',  FALSE),
  (7,  'Trà đá',               5000, 'DANG_BAN',  FALSE),
  (8,  'Cà phê sữa đá',       25000, 'DANG_BAN',  FALSE),
  (9,  'Nước cam ép',         35000, 'DANG_BAN',  FALSE),
  (10, 'Chè khúc bạch',       30000, 'NGUNG_BAN', FALSE),
  (11, 'Trứng ốp la',          8000, 'DANG_BAN',  TRUE),
  (12, 'Thêm thịt bò',        25000, 'DANG_BAN',  TRUE),
  (13, 'Quẩy',                 5000, 'DANG_BAN',  TRUE),
  (14, 'Thêm sữa',             5000, 'DANG_BAN',  TRUE),
  (15, 'Ít đường',                0, 'DANG_BAN',  TRUE);

INSERT INTO NHOM_MON_MON_AN (MaNhom, MaMon) VALUES
  (1, 1), (1, 2),
  (3, 3), (3, 6),
  (2, 4), (2, 5),
  (4, 7), (4, 8), (4, 9),
  (5, 10),
  (6, 11), (6, 12), (6, 13), (6, 14), (6, 15);

INSERT INTO MON_AN_KEM (MaMonChinh, MaMonKem) VALUES
  (1, 11), (1, 12), (1, 13),
  (2, 11), (2, 12), (2, 13),
  (3, 11), (3, 12),
  (4, 11),
  (5, 11),
  (8, 14), (8, 15),
  (9, 15);

INSERT INTO PHUONG_THUC_TT (MaPT, TenPT, LaTrucTuyen) VALUES
  (1, 'Tiền mặt',      FALSE),
  (2, 'Chuyển khoản',  TRUE),
  (3, 'Thẻ POS',       FALSE),
  (4, 'Ví MoMo',       TRUE),
  (5, 'ZaloPay',       TRUE),
  (6, 'VNPay QR',      TRUE);

INSERT INTO CA_LAM_VIEC (MaCa, TienDauCa, TrangThai, MaNVMoCa, GioMo, GioDong, MaQLDuyet) VALUES
  (1, 500000, 'DANG_MO', 6, '2026-11-20 07:00:00', NULL, NULL),
  (2, 500000, 'DANG_MO', 7, '2026-11-20 15:00:00', NULL, NULL),
  (3, 500000, 'DANG_MO', 8, '2026-11-21 07:00:00', NULL, NULL),
  (4, 500000, 'DANG_MO', 9, '2026-11-21 15:00:00', NULL, NULL);

INSERT INTO DON_HANG (MaDon, GioTao, TrangThai, GhiChu, MaCa, MaNVLap) VALUES
  (1, '2026-11-20 08:15:00', 'HOAN_TAT', 'Ít hành',          1, 6),
  (2, '2026-11-20 09:30:00', 'HOAN_TAT', NULL,               1, 6),
  (3, '2026-11-20 18:10:00', 'HOAN_TAT', 'Không cay',        2, 7),
  (4, '2026-11-21 12:20:00', 'HOAN_TAT', NULL,               3, 8),
  (5, '2026-11-21 19:40:00', 'HOAN_TAT', 'Ra món cùng lúc',  4, 9);

INSERT INTO DUNG_BAN (MaDon, MaBan) VALUES
  (1, 1),
  (2, 2), (2, 3),
  (3, 5),
  (4, 1),
  (5, 6);

INSERT INTO DON_HANG_MON_AN (MaDon, MaMon, SoLuong, DonGia) VALUES

  (1, 1,  2, 55000), (1, 11, 1,  8000), (1, 8,  1, 25000), (1, 15, 1,     0),

  (2, 3,  2, 60000), (2, 12, 1, 25000), (2, 9,  2, 35000),

  (3, 4,  3, 65000), (3, 11, 2,  8000), (3, 7,  3,  5000),

  (4, 2,  1, 55000), (4, 13, 2,  5000), (4, 8,  1, 25000), (4, 14, 1,  5000),

  (5, 5,  2, 60000), (5, 11, 1,  8000), (5, 9,  2, 35000);

INSERT INTO THANH_TOAN (MaTT, ThoiDiem, SoTien, TrangThai, GhiChu, MaPT) VALUES
  (1, '2026-11-20 08:58:00', 143000, 'THANH_CONG', NULL,                              1),
  (2, '2026-11-20 10:15:00', 215000, 'THANH_CONG', 'VCB - Mã giao dịch 8841237',      2),
  (3, '2026-11-20 19:05:00', 226000, 'THANH_CONG', NULL,                              1),
  (4, '2026-11-21 12:50:00',  95000, 'THANH_CONG', 'POS - Mã giao dịch 112233',       3),
  (5, '2026-11-21 20:20:00', 198000, 'THANH_CONG', 'MoMo - Mã giao dịch 5520918',     4);

INSERT INTO HOA_DON (MaDon, ThoiDiemLap, TrangThai, MaTT) VALUES
  (1, '2026-11-20 08:50:00', 'DA_THANH_TOAN', 1),
  (2, '2026-11-20 10:05:00', 'DA_THANH_TOAN', 2),
  (3, '2026-11-20 18:55:00', 'DA_THANH_TOAN', 3),
  (4, '2026-11-21 12:40:00', 'DA_THANH_TOAN', 4),
  (5, '2026-11-21 20:10:00', 'DA_THANH_TOAN', 5);

UPDATE CA_LAM_VIEC SET TrangThai = 'DA_DONG', GioDong = '2026-11-20 15:00:00', MaQLDuyet = 2    WHERE MaCa = 1;
UPDATE CA_LAM_VIEC SET TrangThai = 'DA_DONG', GioDong = '2026-11-20 23:00:00', MaQLDuyet = 3    WHERE MaCa = 2;
UPDATE CA_LAM_VIEC SET TrangThai = 'DA_DONG', GioDong = '2026-11-21 15:00:00', MaQLDuyet = 2    WHERE MaCa = 3;
UPDATE CA_LAM_VIEC SET TrangThai = 'DA_DONG', GioDong = '2026-11-21 23:00:00', MaQLDuyet = NULL WHERE MaCa = 4;

INSERT INTO CA_LAM_VIEC (MaCa, TienDauCa, TrangThai, MaNVMoCa, GioMo, GioDong, MaQLDuyet) VALUES
  (5, 500000, 'DANG_MO', 6,  '2026-11-23 07:00:00', NULL, NULL),
  (6, 300000, 'DANG_MO', 10, '2026-11-23 07:30:00', NULL, NULL);

INSERT INTO DON_HANG (MaDon, GioTao, TrangThai, GhiChu, MaCa, MaNVLap) VALUES
  (6, '2026-11-23 11:35:00', 'DANG_PHUC_VU', NULL,                     5, 6),
  (7, '2026-11-23 12:05:00', 'DANG_PHUC_VU', 'Khách có trẻ em',        5, 6),
  (8, '2026-11-23 12:40:00', 'DANG_PHUC_VU', 'Giao hàng trước 13:00',  6, 10);

INSERT INTO DUNG_BAN (MaDon, MaBan) VALUES
  (6, 4),
  (7, 7), (7, 8),
  (8, 13);

INSERT INTO DON_HANG_MON_AN (MaDon, MaMon, SoLuong, DonGia) VALUES

  (6, 6,  2, 58000), (6, 7,  2,  5000),

  (7, 1,  3, 55000), (7, 12, 1, 25000), (7, 13, 3,  5000), (7, 8,  2, 25000), (7, 15, 1,     0),

  (8, 4,  1, 65000), (8, 11, 1,  8000), (8, 8,  1, 25000), (8, 14, 1,  5000);

INSERT INTO HOA_DON (MaDon, ThoiDiemLap, TrangThai, MaTT) VALUES
  (6, '2026-11-23 12:00:00', 'CHUA_THANH_TOAN', NULL);