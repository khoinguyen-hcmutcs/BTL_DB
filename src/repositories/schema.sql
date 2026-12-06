SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS restaurant_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE restaurant_db;

-- -----------------------------------------------------
-- NHAN_VIEN
-- -----------------------------------------------------
CREATE TABLE NHAN_VIEN (
  MaNV         INT AUTO_INCREMENT PRIMARY KEY,
  Ho           VARCHAR(50)  NOT NULL,
  Ten          VARCHAR(50)  NOT NULL,
  MatKhauHash  VARCHAR(255) NOT NULL,
  NgayVaoLam   DATE         NOT NULL
) ENGINE=InnoDB;

-- Multi-valued attribute: SDT
CREATE TABLE NHAN_VIEN_SDT (
  MaNV  INT         NOT NULL,
  SDT   VARCHAR(15) NOT NULL,
  PRIMARY KEY (MaNV, SDT),
  CONSTRAINT fk_nvsdt_nv FOREIGN KEY (MaNV)
    REFERENCES NHAN_VIEN (MaNV)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- QUAN_LY - con của NHAN_VIEN
-- API: management_level is a string (e.g. chủ cửa hàng, quản lý ca)
-- -----------------------------------------------------
CREATE TABLE QUAN_LY (
  MaNV       INT PRIMARY KEY,
  CapQuanLy  VARCHAR(50) NOT NULL,
  CONSTRAINT fk_ql_nv FOREIGN KEY (MaNV)
    REFERENCES NHAN_VIEN (MaNV)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- KHU_VUC
-- API: is_virtual flag. table_count is derived, not stored.
-- -----------------------------------------------------
CREATE TABLE KHU_VUC (
  MaKV       INT AUTO_INCREMENT PRIMARY KEY,
  TenKhuVuc  VARCHAR(100) NOT NULL,
  MaQuanLy   INT NOT NULL,
  LaAo       BOOLEAN NOT NULL DEFAULT FALSE,
  CONSTRAINT fk_kv_ql FOREIGN KEY (MaQuanLy)
    REFERENCES QUAN_LY (MaNV)
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- BAN
-- API: status is derived by the system from orders and payments.
-- -----------------------------------------------------
CREATE TABLE BAN (
  MaBan      INT AUTO_INCREMENT PRIMARY KEY,
  TenBan     VARCHAR(50) NOT NULL,
  TrangThai  VARCHAR(20) NOT NULL DEFAULT 'TRONG',
  MaKV       INT NOT NULL,
  CONSTRAINT fk_ban_kv FOREIGN KEY (MaKV)
    REFERENCES KHU_VUC (MaKV)
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- NHOM_MON
-- -----------------------------------------------------
CREATE TABLE NHOM_MON (
  MaNhom   INT AUTO_INCREMENT PRIMARY KEY,
  TenNhom  VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- MON_AN
-- A side dish (mon kem) is a regular MON_AN with LaMonKem = TRUE. It is hidden from the
-- main menu (WHERE LaMonKem = FALSE) and offered only through MON_AN_KEM.
-- -----------------------------------------------------
CREATE TABLE MON_AN (
  MaMon        INT AUTO_INCREMENT PRIMARY KEY,
  TenMon       VARCHAR(150) NOT NULL,
  GiaNiemYet   BIGINT       NOT NULL CHECK (GiaNiemYet >= 0),
  TrangThai    VARCHAR(20)  NOT NULL DEFAULT 'DANG_BAN',
  LaMonKem     BOOLEAN      NOT NULL DEFAULT FALSE
) ENGINE=InnoDB;

-- Many-to-many: group <-> menu item
CREATE TABLE NHOM_MON_MON_AN (
  MaNhom  INT NOT NULL,
  MaMon   INT NOT NULL,
  PRIMARY KEY (MaNhom, MaMon),
  CONSTRAINT fk_nmma_nhom FOREIGN KEY (MaNhom)
    REFERENCES NHOM_MON (MaNhom)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_nmma_mon FOREIGN KEY (MaMon)
    REFERENCES MON_AN (MaMon)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Many-to-many: item <-> the side dishes offered when it is selected (API: side_item_ids)
-- Rules enforced by the application: MaMonKem must have LaMonKem = TRUE, and an item
-- is not its own side dish (MySQL does not allow a CHECK on columns used in FK referential actions).
CREATE TABLE MON_AN_KEM (
  MaMonChinh  INT NOT NULL,
  MaMonKem    INT NOT NULL,
  PRIMARY KEY (MaMonChinh, MaMonKem),
  CONSTRAINT fk_mak_chinh FOREIGN KEY (MaMonChinh)
    REFERENCES MON_AN (MaMon)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_mak_kem FOREIGN KEY (MaMonKem)
    REFERENCES MON_AN (MaMon)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- CA_LAM_VIEC
-- Rule "one open shift per employee" is enforced by the application.
-- -----------------------------------------------------
CREATE TABLE CA_LAM_VIEC (
  MaCa        INT AUTO_INCREMENT PRIMARY KEY,
  TienDauCa   BIGINT      NOT NULL DEFAULT 0 CHECK (TienDauCa >= 0),
  TrangThai   VARCHAR(20) NOT NULL DEFAULT 'DANG_MO',
  MaNVMoCa    INT NOT NULL,
  GioMo       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  GioDong     DATETIME NULL,
  MaQLDuyet   INT NULL,
  CONSTRAINT fk_ca_nvmo FOREIGN KEY (MaNVMoCa)
    REFERENCES NHAN_VIEN (MaNV)
    ON UPDATE CASCADE,
  CONSTRAINT fk_ca_qlduyet FOREIGN KEY (MaQLDuyet)
    REFERENCES QUAN_LY (MaNV)
    ON UPDATE CASCADE,
  CONSTRAINT chk_ca_gio CHECK (GioDong IS NULL OR GioDong >= GioMo)
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- PHUONG_THUC_TT - read-only list in the API, so it is seeded below
-- -----------------------------------------------------
CREATE TABLE PHUONG_THUC_TT (
  MaPT         INT AUTO_INCREMENT PRIMARY KEY,
  TenPT        VARCHAR(50) NOT NULL,
  LaTrucTuyen  BOOLEAN NOT NULL DEFAULT FALSE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- THANH_TOAN - log record, read-only after creation
-- -----------------------------------------------------
CREATE TABLE THANH_TOAN (
  MaTT       INT AUTO_INCREMENT PRIMARY KEY,
  ThoiDiem   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  SoTien     BIGINT       NOT NULL CHECK (SoTien >= 0),
  TrangThai  VARCHAR(20)  NOT NULL DEFAULT 'THANH_CONG',
  GhiChu     VARCHAR(255) NULL,
  MaPT       INT NOT NULL,
  CONSTRAINT fk_tt_pt FOREIGN KEY (MaPT)
    REFERENCES PHUONG_THUC_TT (MaPT)
    ON UPDATE CASCADE,
  INDEX idx_tt_thoidiem (ThoiDiem)
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- DON_HANG
-- -----------------------------------------------------
CREATE TABLE DON_HANG (
  MaDon      INT AUTO_INCREMENT PRIMARY KEY,
  GioTao     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  TrangThai  VARCHAR(20)  NOT NULL DEFAULT 'DANG_PHUC_VU',
  GhiChu     VARCHAR(255) NULL,
  MaCa       INT NOT NULL,
  MaNVLap    INT NOT NULL,
  CONSTRAINT fk_don_ca FOREIGN KEY (MaCa)
    REFERENCES CA_LAM_VIEC (MaCa)
    ON UPDATE CASCADE,
  CONSTRAINT fk_don_nv FOREIGN KEY (MaNVLap)
    REFERENCES NHAN_VIEN (MaNV)
    ON UPDATE CASCADE,
  INDEX idx_don_trangthai (TrangThai)
) ENGINE=InnoDB;

-- DON_HANG <-> BAN
CREATE TABLE DUNG_BAN (
  MaDon  INT NOT NULL,
  MaBan  INT NOT NULL,
  PRIMARY KEY (MaDon, MaBan),
  CONSTRAINT fk_db_don FOREIGN KEY (MaDon)
    REFERENCES DON_HANG (MaDon)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_db_ban FOREIGN KEY (MaBan)
    REFERENCES BAN (MaBan)
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- DON_HANG <-> MON_AN: order lines (API: items[]). Side dishes are ordinary lines here.
-- Rule enforced by the application: a side dish line must be attached (MON_AN_KEM)
-- to another item in the same order.
CREATE TABLE DON_HANG_MON_AN (
  MaDon    INT NOT NULL,
  MaMon    INT NOT NULL,
  SoLuong  INT    NOT NULL CHECK (SoLuong > 0),
  DonGia   BIGINT NOT NULL CHECK (DonGia >= 0),
  PRIMARY KEY (MaDon, MaMon),
  CONSTRAINT fk_dhma_don FOREIGN KEY (MaDon)
    REFERENCES DON_HANG (MaDon)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_dhma_mon FOREIGN KEY (MaMon)
    REFERENCES MON_AN (MaMon)
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- HOA_DON - 1:1 DON_HANG, and at most one payment per invoice
-- total is derived (sum of SoLuong * DonGia over DON_HANG_MON_AN), not stored.
-- Payments are never deleted, so no ON DELETE SET NULL on MaTT.
-- -----------------------------------------------------
CREATE TABLE HOA_DON (
  MaDon        INT PRIMARY KEY,
  ThoiDiemLap  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  TrangThai    VARCHAR(20) NOT NULL DEFAULT 'CHUA_THANH_TOAN',
  MaTT         INT NULL UNIQUE,
  CONSTRAINT fk_hd_don FOREIGN KEY (MaDon)
    REFERENCES DON_HANG (MaDon)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_hd_tt FOREIGN KEY (MaTT)
    REFERENCES THANH_TOAN (MaTT)
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =====================================================
-- STORED PROCEDURES - MON_AN (cau 2.1 va 2.3)
-- Ma loi tu dinh nghia (MYSQL_ERRNO), tang Python doi sang ma HTTP:
--   32400 = du lieu khong hop le (400)
--   32404 = khong tim thay (404)
--   32409 = dang duoc su dung, khong the xoa (409)
-- group_ids va side_item_ids truyen vao dang chuoi JSON, vd '[1, 3]'.
-- =====================================================
DELIMITER $$

-- Kiem tra du lieu chung cho them va sua mon.
-- p_ma_mon = NULL khi them moi.
CREATE PROCEDURE kiem_tra_mon(
  IN p_ma_mon     INT,
  IN p_ten        VARCHAR(255),
  IN p_gia        BIGINT,
  IN p_trangthai  VARCHAR(50),
  IN p_nhom_json  JSON,
  IN p_la_mon_kem BOOLEAN,
  IN p_kem_json   JSON
)
BEGIN
  DECLARE v_so_luong INT;
  DECLARE v_so_khac  INT;

  -- Ten mon
  IF p_ten IS NULL OR TRIM(p_ten) = '' THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'name must not be empty';
  END IF;
  IF CHAR_LENGTH(TRIM(p_ten)) > 150 THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'name must be at most 150 characters';
  END IF;

  -- Gia niem yet
  IF p_gia IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'price is required';
  END IF;
  IF p_gia < 0 THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'price must not be negative';
  END IF;

  -- Trang thai kinh doanh
  IF p_trangthai IS NULL OR p_trangthai NOT IN ('DANG_BAN', 'NGUNG_BAN') THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'status must be one of: DANG_BAN, NGUNG_BAN';
  END IF;

  IF p_la_mon_kem IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'is_side_dish is required';
  END IF;

  -- Nhom mon: mang so nguyen, khong rong, khong trung, phai ton tai
  IF p_nhom_json IS NULL OR JSON_TYPE(p_nhom_json) <> 'ARRAY' THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'group_ids must be an array';
  END IF;
  IF JSON_LENGTH(p_nhom_json) = 0 THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'A menu item must belong to at least one menu group';
  END IF;
  IF EXISTS (SELECT 1 FROM JSON_TABLE(p_nhom_json, '$[*]' COLUMNS (v JSON PATH '$')) j
             WHERE JSON_TYPE(j.v) NOT IN ('INTEGER', 'UNSIGNED INTEGER')) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'group_ids must contain only integers';
  END IF;
  SELECT COUNT(*), COUNT(DISTINCT j.id) INTO v_so_luong, v_so_khac
    FROM JSON_TABLE(p_nhom_json, '$[*]' COLUMNS (id INT PATH '$')) j;
  IF v_so_luong <> v_so_khac THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'group_ids must not contain duplicates';
  END IF;
  IF EXISTS (SELECT 1 FROM JSON_TABLE(p_nhom_json, '$[*]' COLUMNS (id INT PATH '$')) j
             LEFT JOIN NHOM_MON n ON n.MaNhom = j.id
             WHERE n.MaNhom IS NULL) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'A menu group in group_ids does not exist';
  END IF;

  -- Mon kem: mang so nguyen, khong trung, ton tai, la mon kem, khong phai chinh no
  IF p_kem_json IS NULL OR JSON_TYPE(p_kem_json) <> 'ARRAY' THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'side_item_ids must be an array';
  END IF;
  IF EXISTS (SELECT 1 FROM JSON_TABLE(p_kem_json, '$[*]' COLUMNS (v JSON PATH '$')) j
             WHERE JSON_TYPE(j.v) NOT IN ('INTEGER', 'UNSIGNED INTEGER')) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'side_item_ids must contain only integers';
  END IF;
  SELECT COUNT(*), COUNT(DISTINCT j.id) INTO v_so_luong, v_so_khac
    FROM JSON_TABLE(p_kem_json, '$[*]' COLUMNS (id INT PATH '$')) j;
  IF v_so_luong <> v_so_khac THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'side_item_ids must not contain duplicates';
  END IF;
  IF p_ma_mon IS NOT NULL AND EXISTS (
       SELECT 1 FROM JSON_TABLE(p_kem_json, '$[*]' COLUMNS (id INT PATH '$')) j
       WHERE j.id = p_ma_mon) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'An item cannot be its own side dish';
  END IF;
  IF EXISTS (SELECT 1 FROM JSON_TABLE(p_kem_json, '$[*]' COLUMNS (id INT PATH '$')) j
             LEFT JOIN MON_AN m ON m.MaMon = j.id
             WHERE m.MaMon IS NULL) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'A side dish in side_item_ids does not exist';
  END IF;
  IF EXISTS (SELECT 1 FROM JSON_TABLE(p_kem_json, '$[*]' COLUMNS (id INT PATH '$')) j
             JOIN MON_AN m ON m.MaMon = j.id
             WHERE m.LaMonKem = FALSE) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'An item in side_item_ids is not a side dish';
  END IF;

  -- Mon dang duoc gan lam mon kem cho mon khac thi khong duoc bo co mon kem
  IF p_ma_mon IS NOT NULL AND p_la_mon_kem = FALSE AND EXISTS (
       SELECT 1 FROM MON_AN_KEM WHERE MaMonKem = p_ma_mon) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'This item is attached as a side dish to other items, so is_side_dish must stay true';
  END IF;
END$$

-- 2.1 Them mon. Tra ve 1 dong: id cua mon moi.
CREATE PROCEDURE them_mon(
  IN p_ten        VARCHAR(255),
  IN p_gia        BIGINT,
  IN p_trangthai  VARCHAR(50),
  IN p_nhom_json  JSON,
  IN p_la_mon_kem BOOLEAN,
  IN p_kem_json   JSON
)
BEGIN
  DECLARE v_ma_mon INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  CALL kiem_tra_mon(NULL, p_ten, p_gia, p_trangthai, p_nhom_json, p_la_mon_kem, p_kem_json);

  START TRANSACTION;
  INSERT INTO MON_AN (TenMon, GiaNiemYet, TrangThai, LaMonKem)
  VALUES (TRIM(p_ten), p_gia, p_trangthai, p_la_mon_kem);
  SET v_ma_mon = LAST_INSERT_ID();

  INSERT INTO NHOM_MON_MON_AN (MaNhom, MaMon)
  SELECT j.id, v_ma_mon FROM JSON_TABLE(p_nhom_json, '$[*]' COLUMNS (id INT PATH '$')) j;

  INSERT INTO MON_AN_KEM (MaMonChinh, MaMonKem)
  SELECT v_ma_mon, j.id FROM JSON_TABLE(p_kem_json, '$[*]' COLUMNS (id INT PATH '$')) j;
  COMMIT;

  SELECT v_ma_mon AS id;
END$$

-- 2.1 Sua mon: thay toan bo thong tin, danh sach nhom va danh sach mon kem.
CREATE PROCEDURE sua_mon(
  IN p_ma_mon     INT,
  IN p_ten        VARCHAR(255),
  IN p_gia        BIGINT,
  IN p_trangthai  VARCHAR(50),
  IN p_nhom_json  JSON,
  IN p_la_mon_kem BOOLEAN,
  IN p_kem_json   JSON
)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  IF p_ma_mon IS NULL OR NOT EXISTS (SELECT 1 FROM MON_AN WHERE MaMon = p_ma_mon) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32404,
      MESSAGE_TEXT = 'Menu item not found';
  END IF;

  CALL kiem_tra_mon(p_ma_mon, p_ten, p_gia, p_trangthai, p_nhom_json, p_la_mon_kem, p_kem_json);

  START TRANSACTION;
  UPDATE MON_AN
     SET TenMon = TRIM(p_ten), GiaNiemYet = p_gia,
         TrangThai = p_trangthai, LaMonKem = p_la_mon_kem
   WHERE MaMon = p_ma_mon;

  DELETE FROM NHOM_MON_MON_AN WHERE MaMon = p_ma_mon;
  INSERT INTO NHOM_MON_MON_AN (MaNhom, MaMon)
  SELECT j.id, p_ma_mon FROM JSON_TABLE(p_nhom_json, '$[*]' COLUMNS (id INT PATH '$')) j;

  DELETE FROM MON_AN_KEM WHERE MaMonChinh = p_ma_mon;
  INSERT INTO MON_AN_KEM (MaMonChinh, MaMonKem)
  SELECT p_ma_mon, j.id FROM JSON_TABLE(p_kem_json, '$[*]' COLUMNS (id INT PATH '$')) j;
  COMMIT;
END$$

-- 2.1 Xoa mon.
-- Duoc xoa: mon nhap sai hoac khong con kinh doanh va chua tung duoc goi.
-- Khong duoc xoa: mon da nam trong don hang (giu lich su don, hoa don, doanh thu);
-- khi do chuyen trang thai sang NGUNG_BAN thay vi xoa.
-- Lien ket nhom mon va mon kem tu xoa theo ON DELETE CASCADE.
CREATE PROCEDURE xoa_mon(IN p_ma_mon INT)
BEGIN
  IF p_ma_mon IS NULL OR NOT EXISTS (SELECT 1 FROM MON_AN WHERE MaMon = p_ma_mon) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32404,
      MESSAGE_TEXT = 'Menu item not found';
  END IF;

  IF EXISTS (SELECT 1 FROM DON_HANG_MON_AN WHERE MaMon = p_ma_mon) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'Menu item is still in use';
  END IF;

  DELETE FROM MON_AN WHERE MaMon = p_ma_mon;
END$$

-- 2.3 Tim kiem, loc va sap xep mon an (MON_AN, NHOM_MON_MON_AN, MON_AN_KEM).
-- Tham so NULL = khong loc. p_sap_xep: name, -name, price, -price, id, -id
-- (dau '-' la giam dan). group_ids / side_item_ids tra ve dang chuoi '1,3'.
CREATE PROCEDURE tim_mon(
  IN p_tu_khoa    VARCHAR(150),
  IN p_ma_nhom    INT,
  IN p_trangthai  VARCHAR(20),
  IN p_la_mon_kem BOOLEAN,
  IN p_sap_xep    VARCHAR(20)
)
BEGIN
  IF p_sap_xep IS NOT NULL
     AND p_sap_xep NOT IN ('name', '-name', 'price', '-price', 'id', '-id') THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'sort must be one of: name, -name, price, -price, id, -id';
  END IF;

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
   WHERE (p_tu_khoa IS NULL OR m.TenMon LIKE CONCAT('%', TRIM(p_tu_khoa), '%'))
     AND (p_ma_nhom IS NULL OR EXISTS (
            SELECT 1 FROM NHOM_MON_MON_AN g
             WHERE g.MaMon = m.MaMon AND g.MaNhom = p_ma_nhom))
     AND (p_trangthai IS NULL OR m.TrangThai = p_trangthai)
     AND (p_la_mon_kem IS NULL OR m.LaMonKem = p_la_mon_kem)
   ORDER BY
     CASE WHEN p_sap_xep = 'name'   THEN m.TenMon     END ASC,
     CASE WHEN p_sap_xep = '-name'  THEN m.TenMon     END DESC,
     CASE WHEN p_sap_xep = 'price'  THEN m.GiaNiemYet END ASC,
     CASE WHEN p_sap_xep = '-price' THEN m.GiaNiemYet END DESC,
     CASE WHEN p_sap_xep = '-id'    THEN m.MaMon      END DESC,
     m.MaMon ASC;
END$$

DELIMITER ;
