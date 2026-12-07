SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS restaurant_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE restaurant_db;

-- tables
CREATE TABLE NHAN_VIEN (
  MaNV         INT AUTO_INCREMENT PRIMARY KEY,
  Ho           VARCHAR(50)  NOT NULL,
  Ten          VARCHAR(50)  NOT NULL,
  MatKhauHash  VARCHAR(255) NOT NULL,
  NgayVaoLam   DATE         NOT NULL,
  CONSTRAINT chk_nv_ho   CHECK (CHAR_LENGTH(TRIM(Ho)) > 0),
  CONSTRAINT chk_nv_ten  CHECK (CHAR_LENGTH(TRIM(Ten)) > 0),
  CONSTRAINT chk_nv_hash CHECK (CHAR_LENGTH(MatKhauHash) >= 50)
) ENGINE=InnoDB;

CREATE TABLE NHAN_VIEN_SDT (
  MaNV  INT         NOT NULL,
  SDT   VARCHAR(15) NOT NULL,
  PRIMARY KEY (MaNV, SDT),
  CONSTRAINT fk_nvsdt_nv FOREIGN KEY (MaNV)
    REFERENCES NHAN_VIEN (MaNV)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_sdt CHECK (SDT REGEXP '^[+]?[0-9]{8,14}$')
) ENGINE=InnoDB;

CREATE TABLE QUAN_LY (
  MaNV       INT PRIMARY KEY,
  CapQuanLy  VARCHAR(50) NOT NULL,
  CONSTRAINT fk_ql_nv FOREIGN KEY (MaNV)
    REFERENCES NHAN_VIEN (MaNV)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_ql_cap CHECK (CHAR_LENGTH(TRIM(CapQuanLy)) > 0)
) ENGINE=InnoDB;

CREATE TABLE KHU_VUC (
  MaKV       INT AUTO_INCREMENT PRIMARY KEY,
  TenKhuVuc  VARCHAR(100) NOT NULL,
  MaQuanLy   INT NOT NULL,
  LaAo       BOOLEAN NOT NULL DEFAULT FALSE,
  CONSTRAINT fk_kv_ql FOREIGN KEY (MaQuanLy)
    REFERENCES QUAN_LY (MaNV)
    ON UPDATE CASCADE,
  CONSTRAINT chk_kv_ten CHECK (CHAR_LENGTH(TRIM(TenKhuVuc)) > 0)
) ENGINE=InnoDB;

CREATE TABLE BAN (
  MaBan      INT AUTO_INCREMENT PRIMARY KEY,
  TenBan     VARCHAR(50) NOT NULL,
  TrangThai  VARCHAR(20) NOT NULL DEFAULT 'TRONG',
  MaKV       INT NOT NULL,
  CONSTRAINT fk_ban_kv FOREIGN KEY (MaKV)
    REFERENCES KHU_VUC (MaKV)
    ON UPDATE CASCADE,
  CONSTRAINT chk_ban_ten CHECK (CHAR_LENGTH(TRIM(TenBan)) > 0),
  CONSTRAINT chk_ban_trangthai CHECK (TrangThai IN ('TRONG', 'DANG_SU_DUNG'))
) ENGINE=InnoDB;

CREATE TABLE NHOM_MON (
  MaNhom   INT AUTO_INCREMENT PRIMARY KEY,
  TenNhom  VARCHAR(100) NOT NULL,
  CONSTRAINT chk_nhom_ten CHECK (CHAR_LENGTH(TRIM(TenNhom)) > 0)
) ENGINE=InnoDB;

CREATE TABLE MON_AN (
  MaMon        INT AUTO_INCREMENT PRIMARY KEY,
  TenMon       VARCHAR(150) NOT NULL,
  GiaNiemYet   BIGINT       NOT NULL CHECK (GiaNiemYet >= 0),
  TrangThai    VARCHAR(20)  NOT NULL DEFAULT 'DANG_BAN',
  LaMonKem     BOOLEAN      NOT NULL DEFAULT FALSE,
  CONSTRAINT chk_mon_ten CHECK (CHAR_LENGTH(TRIM(TenMon)) > 0),
  CONSTRAINT chk_mon_trangthai CHECK (TrangThai IN ('DANG_BAN', 'NGUNG_BAN'))
) ENGINE=InnoDB;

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
  CONSTRAINT chk_ca_gio CHECK (GioDong IS NULL OR GioDong > GioMo),
  CONSTRAINT chk_ca_trangthai CHECK (TrangThai IN ('DANG_MO', 'DA_DONG')),
  CONSTRAINT chk_ca_trangthai_gio CHECK (
    (TrangThai = 'DANG_MO' AND GioDong IS NULL) OR (TrangThai = 'DA_DONG' AND GioDong IS NOT NULL))
) ENGINE=InnoDB;

CREATE TABLE PHUONG_THUC_TT (
  MaPT         INT AUTO_INCREMENT PRIMARY KEY,
  TenPT        VARCHAR(50) NOT NULL,
  LaTrucTuyen  BOOLEAN NOT NULL DEFAULT FALSE,
  CONSTRAINT chk_pt_ten CHECK (CHAR_LENGTH(TRIM(TenPT)) > 0)
) ENGINE=InnoDB;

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
  CONSTRAINT chk_tt_trangthai CHECK (TrangThai IN ('THANH_CONG')),
  INDEX idx_tt_thoidiem (ThoiDiem)
) ENGINE=InnoDB;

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
  CONSTRAINT chk_don_trangthai CHECK (TrangThai IN ('DANG_PHUC_VU', 'HOAN_TAT')),
  INDEX idx_don_trangthai (TrangThai)
) ENGINE=InnoDB;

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

CREATE TABLE HOA_DON (
  MaDon        INT PRIMARY KEY,
  ThoiDiemLap  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  TrangThai    VARCHAR(20) NOT NULL DEFAULT 'CHUA_THANH_TOAN',
  MaTT         INT NULL UNIQUE,
  TongTien     BIGINT      NOT NULL DEFAULT 0 CHECK (TongTien >= 0),
  CONSTRAINT fk_hd_don FOREIGN KEY (MaDon)
    REFERENCES DON_HANG (MaDon)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_hd_tt FOREIGN KEY (MaTT)
    REFERENCES THANH_TOAN (MaTT)
    ON UPDATE CASCADE,
  CONSTRAINT chk_hd_trangthai CHECK (TrangThai IN ('CHUA_THANH_TOAN', 'DA_THANH_TOAN'))
) ENGINE=InnoDB;

DELIMITER $$

-- procedures (error codes: 32400 invalid data, 32404 not found, 32409 conflict)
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

  IF p_ten IS NULL OR TRIM(p_ten) = '' THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'name must not be empty';
  END IF;
  IF CHAR_LENGTH(TRIM(p_ten)) > 150 THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'name must be at most 150 characters';
  END IF;

  IF p_gia IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'price is required';
  END IF;
  IF p_gia < 0 THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'price must not be negative';
  END IF;

  IF p_trangthai IS NULL OR p_trangthai NOT IN ('DANG_BAN', 'NGUNG_BAN') THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'status must be one of: DANG_BAN, NGUNG_BAN';
  END IF;

  IF p_la_mon_kem IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'is_side_dish is required';
  END IF;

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

  IF p_ma_mon IS NOT NULL AND p_la_mon_kem = FALSE AND EXISTS (
       SELECT 1 FROM MON_AN_KEM WHERE MaMonKem = p_ma_mon) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'This item is attached as a side dish to other items, so is_side_dish must stay true';
  END IF;
END$$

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

  INSERT INTO NHOM_MON_MON_AN (MaNhom, MaMon)
  SELECT j.id, p_ma_mon FROM JSON_TABLE(p_nhom_json, '$[*]' COLUMNS (id INT PATH '$')) j
  ON DUPLICATE KEY UPDATE MaNhom = NHOM_MON_MON_AN.MaNhom;
  DELETE FROM NHOM_MON_MON_AN
   WHERE MaMon = p_ma_mon
     AND MaNhom NOT IN (SELECT j.id FROM JSON_TABLE(p_nhom_json, '$[*]' COLUMNS (id INT PATH '$')) j);

  DELETE FROM MON_AN_KEM WHERE MaMonChinh = p_ma_mon;
  INSERT INTO MON_AN_KEM (MaMonChinh, MaMonKem)
  SELECT p_ma_mon, j.id FROM JSON_TABLE(p_kem_json, '$[*]' COLUMNS (id INT PATH '$')) j;
  COMMIT;
END$$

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

CREATE PROCEDURE kiem_tra_ban_dang_dung(
  IN p_ma_ban INT,
  IN p_ma_don INT
)
BEGIN
  DECLARE v_don_khac INT;
  DECLARE v_ten_ban  VARCHAR(50);
  DECLARE v_thong_bao VARCHAR(128);

  SELECT MIN(d.MaDon) INTO v_don_khac
    FROM DUNG_BAN db
    JOIN DON_HANG d ON d.MaDon = db.MaDon
   WHERE db.MaBan = p_ma_ban
     AND db.MaDon <> p_ma_don
     AND d.TrangThai = 'DANG_PHUC_VU';

  IF v_don_khac IS NOT NULL THEN
    SELECT TenBan INTO v_ten_ban FROM BAN WHERE MaBan = p_ma_ban;
    SET v_thong_bao = CONCAT('Table ', v_ten_ban, ' is already used by order ',
                             v_don_khac, ' that is being served');
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409, MESSAGE_TEXT = v_thong_bao;
  END IF;
END$$

CREATE PROCEDURE cap_nhat_tong_tien_hoa_don(IN p_ma_don INT)
BEGIN
  UPDATE HOA_DON
     SET TongTien = (SELECT COALESCE(SUM(SoLuong * DonGia), 0)
                       FROM DON_HANG_MON_AN
                      WHERE MaDon = p_ma_don)
   WHERE MaDon = p_ma_don;
END$$

CREATE PROCEDURE thong_ke_doanh_thu_ca(
  IN p_tu_ngay              DATE,
  IN p_den_ngay             DATE,
  IN p_ma_pt                INT,
  IN p_doanh_thu_toi_thieu  BIGINT
)
BEGIN
  SELECT c.MaCa                         AS shift_id,
         CONCAT(nv.Ho, ' ', nv.Ten)     AS opened_by,
         c.GioMo                        AS opened_at,
         pt.TenPT                       AS payment_method,
         COUNT(t.MaTT)                  AS payment_count,
         SUM(t.SoTien)                  AS revenue
    FROM CA_LAM_VIEC c
    JOIN NHAN_VIEN nv      ON nv.MaNV = c.MaNVMoCa
    JOIN DON_HANG d        ON d.MaCa = c.MaCa
    JOIN HOA_DON h         ON h.MaDon = d.MaDon
    JOIN THANH_TOAN t      ON t.MaTT = h.MaTT
    JOIN PHUONG_THUC_TT pt ON pt.MaPT = t.MaPT
   WHERE t.TrangThai = 'THANH_CONG'
     AND (p_tu_ngay  IS NULL OR t.ThoiDiem >= p_tu_ngay)
     AND (p_den_ngay IS NULL OR t.ThoiDiem <  DATE_ADD(p_den_ngay, INTERVAL 1 DAY))
     AND (p_ma_pt    IS NULL OR pt.MaPT = p_ma_pt)
   GROUP BY c.MaCa, nv.MaNV, nv.Ho, nv.Ten, c.GioMo, pt.MaPT, pt.TenPT
  HAVING SUM(t.SoTien) >= COALESCE(p_doanh_thu_toi_thieu, 0)
   ORDER BY c.GioMo DESC, revenue DESC;
END$$

CREATE PROCEDURE kiem_tra_ca_lam_viec(
  IN p_ma_ca       INT,
  IN p_ma_nv       INT,
  IN p_trang_thai  VARCHAR(20),
  IN p_ma_ql_duyet INT
)
BEGIN
  IF p_trang_thai = 'DANG_MO' AND EXISTS (
       SELECT 1 FROM CA_LAM_VIEC
        WHERE MaNVMoCa = p_ma_nv AND TrangThai = 'DANG_MO' AND MaCa <> p_ma_ca) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'Employee already has an open shift';
  END IF;
  IF p_ma_ql_duyet IS NOT NULL AND p_trang_thai <> 'DA_DONG' THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'Only a closed shift can be approved';
  END IF;
END$$

CREATE PROCEDURE kiem_tra_don_day_du(IN p_ma_don INT)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM DUNG_BAN WHERE MaDon = p_ma_don) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'An order must have at least one table';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM DON_HANG_MON_AN WHERE MaDon = p_ma_don) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'An order must have at least one menu item';
  END IF;

  IF EXISTS (SELECT 1
               FROM DON_HANG_MON_AN l
               JOIN MON_AN m ON m.MaMon = l.MaMon
              WHERE l.MaDon = p_ma_don
                AND m.LaMonKem = TRUE
                AND NOT EXISTS (SELECT 1
                                  FROM MON_AN_KEM k
                                  JOIN DON_HANG_MON_AN o ON o.MaMon = k.MaMonChinh AND o.MaDon = l.MaDon
                                 WHERE k.MaMonKem = l.MaMon)) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'A side dish in the order is not attached to another item of the order';
  END IF;
END$$

CREATE PROCEDURE kiem_tra_mon_kem(IN p_ma_mon_chinh INT, IN p_ma_mon_kem INT)
BEGIN
  IF p_ma_mon_chinh = p_ma_mon_kem THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'An item cannot be its own side dish';
  END IF;
  IF (SELECT LaMonKem FROM MON_AN WHERE MaMon = p_ma_mon_kem) = FALSE THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'An item attached as a side dish must be a side dish';
  END IF;
END$$

-- functions
CREATE FUNCTION fn_so_tien_con_phai_thu(p_ma_don INT)
RETURNS BIGINT
READS SQL DATA
BEGIN
  DECLARE v_het       BOOLEAN DEFAULT FALSE;
  DECLARE v_so_luong  INT;
  DECLARE v_don_gia   BIGINT;
  DECLARE v_tong      BIGINT DEFAULT 0;
  DECLARE v_da_tra    BIGINT DEFAULT 0;
  DECLARE cur_dong CURSOR FOR
    SELECT SoLuong, DonGia FROM DON_HANG_MON_AN WHERE MaDon = p_ma_don;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_het = TRUE;

  IF p_ma_don IS NULL OR p_ma_don <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'order id must be a positive integer';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM DON_HANG WHERE MaDon = p_ma_don) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32404,
      MESSAGE_TEXT = 'Order not found';
  END IF;

  OPEN cur_dong;
  doc_dong: LOOP
    FETCH cur_dong INTO v_so_luong, v_don_gia;
    IF v_het THEN
      LEAVE doc_dong;
    END IF;
    SET v_tong = v_tong + v_so_luong * v_don_gia;
  END LOOP;
  CLOSE cur_dong;

  SELECT COALESCE(SUM(t.SoTien), 0) INTO v_da_tra
    FROM HOA_DON h
    JOIN THANH_TOAN t ON t.MaTT = h.MaTT
   WHERE h.MaDon = p_ma_don;

  IF v_da_tra >= v_tong THEN
    RETURN 0;
  END IF;
  RETURN v_tong - v_da_tra;
END$$

CREATE FUNCTION fn_gio_lam_trong_thang(
  p_ma_nv INT,
  p_thang INT,
  p_nam   INT
)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
  DECLARE v_het        BOOLEAN DEFAULT FALSE;
  DECLARE v_ngay_vao   DATE;
  DECLARE v_dau_thang  DATE;
  DECLARE v_gio_mo     DATETIME;
  DECLARE v_gio_dong   DATETIME;
  DECLARE v_phut       INT DEFAULT 0;
  DECLARE cur_ca CURSOR FOR
    SELECT GioMo, GioDong
      FROM CA_LAM_VIEC
     WHERE MaNVMoCa = p_ma_nv
       AND GioMo >= v_dau_thang
       AND GioMo <  DATE_ADD(v_dau_thang, INTERVAL 1 MONTH)
     ORDER BY GioMo;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_het = TRUE;

  IF p_ma_nv IS NULL OR p_ma_nv <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'employee id must be a positive integer';
  END IF;
  IF p_thang IS NULL OR p_thang NOT BETWEEN 1 AND 12 THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'month must be between 1 and 12';
  END IF;
  IF p_nam IS NULL OR p_nam NOT BETWEEN 2000 AND 2100 THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'year must be between 2000 and 2100';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM NHAN_VIEN WHERE MaNV = p_ma_nv) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32404,
      MESSAGE_TEXT = 'Employee not found';
  END IF;

  SET v_dau_thang = STR_TO_DATE(CONCAT(p_nam, '-', p_thang, '-01'), '%Y-%m-%d');
  SELECT NgayVaoLam INTO v_ngay_vao FROM NHAN_VIEN WHERE MaNV = p_ma_nv;

  IF v_ngay_vao > LAST_DAY(v_dau_thang) THEN
    RETURN 0;
  END IF;

  OPEN cur_ca;
  doc_ca: LOOP
    FETCH cur_ca INTO v_gio_mo, v_gio_dong;
    IF v_het THEN
      LEAVE doc_ca;
    END IF;

    IF v_gio_dong IS NOT NULL THEN
      SET v_phut = v_phut + TIMESTAMPDIFF(MINUTE, v_gio_mo, v_gio_dong);
    END IF;
  END LOOP;
  CLOSE cur_ca;

  RETURN ROUND(v_phut / 60, 2);
END$$

-- triggers
CREATE TRIGGER trg_dung_ban_truoc_them
BEFORE INSERT ON DUNG_BAN
FOR EACH ROW
BEGIN
  IF (SELECT TrangThai FROM DON_HANG WHERE MaDon = NEW.MaDon) = 'DANG_PHUC_VU' THEN
    CALL kiem_tra_ban_dang_dung(NEW.MaBan, NEW.MaDon);
  END IF;
END$$

CREATE TRIGGER trg_dung_ban_truoc_sua
BEFORE UPDATE ON DUNG_BAN
FOR EACH ROW
BEGIN
  IF (NEW.MaBan <> OLD.MaBan OR NEW.MaDon <> OLD.MaDon)
     AND (SELECT TrangThai FROM DON_HANG WHERE MaDon = NEW.MaDon) = 'DANG_PHUC_VU' THEN
    CALL kiem_tra_ban_dang_dung(NEW.MaBan, NEW.MaDon);
  END IF;
END$$

CREATE TRIGGER trg_don_hang_truoc_sua
BEFORE UPDATE ON DON_HANG
FOR EACH ROW
BEGIN
  DECLARE v_ban INT;

  IF NEW.TrangThai = 'DANG_PHUC_VU' AND OLD.TrangThai <> 'DANG_PHUC_VU' THEN

    SELECT MIN(x.MaBan) INTO v_ban
      FROM DUNG_BAN x
     WHERE x.MaDon = NEW.MaDon
       AND EXISTS (SELECT 1
                     FROM DUNG_BAN y
                     JOIN DON_HANG d ON d.MaDon = y.MaDon
                    WHERE y.MaBan = x.MaBan
                      AND y.MaDon <> x.MaDon
                      AND d.TrangThai = 'DANG_PHUC_VU');
    IF v_ban IS NOT NULL THEN
      CALL kiem_tra_ban_dang_dung(v_ban, NEW.MaDon);
    END IF;
  END IF;
END$$

CREATE TRIGGER trg_hoa_don_truoc_them
BEFORE INSERT ON HOA_DON
FOR EACH ROW
BEGIN
  SET NEW.TongTien = (SELECT COALESCE(SUM(SoLuong * DonGia), 0)
                        FROM DON_HANG_MON_AN
                       WHERE MaDon = NEW.MaDon);
END$$

CREATE TRIGGER trg_dhma_sau_them
AFTER INSERT ON DON_HANG_MON_AN
FOR EACH ROW
BEGIN
  CALL cap_nhat_tong_tien_hoa_don(NEW.MaDon);
END$$

CREATE TRIGGER trg_dhma_sau_sua
AFTER UPDATE ON DON_HANG_MON_AN
FOR EACH ROW
BEGIN
  CALL cap_nhat_tong_tien_hoa_don(NEW.MaDon);
  IF OLD.MaDon <> NEW.MaDon THEN
    CALL cap_nhat_tong_tien_hoa_don(OLD.MaDon);
  END IF;
END$$

CREATE TRIGGER trg_dhma_sau_xoa
AFTER DELETE ON DON_HANG_MON_AN
FOR EACH ROW
BEGIN
  CALL cap_nhat_tong_tien_hoa_don(OLD.MaDon);
END$$

CREATE TRIGGER trg_ca_truoc_them
BEFORE INSERT ON CA_LAM_VIEC
FOR EACH ROW
BEGIN
  CALL kiem_tra_ca_lam_viec(NEW.MaCa, NEW.MaNVMoCa, NEW.TrangThai, NEW.MaQLDuyet);
END$$

CREATE TRIGGER trg_ca_truoc_sua
BEFORE UPDATE ON CA_LAM_VIEC
FOR EACH ROW
BEGIN
  CALL kiem_tra_ca_lam_viec(NEW.MaCa, NEW.MaNVMoCa, NEW.TrangThai, NEW.MaQLDuyet);
END$$

CREATE TRIGGER trg_don_hang_truoc_them
BEFORE INSERT ON DON_HANG
FOR EACH ROW
BEGIN
  IF (SELECT TrangThai FROM CA_LAM_VIEC WHERE MaCa = NEW.MaCa) = 'DA_DONG' THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'Shift is closed and cannot receive new orders';
  END IF;
END$$

CREATE TRIGGER trg_don_hang_doi_ca
BEFORE UPDATE ON DON_HANG
FOR EACH ROW
BEGIN
  IF NEW.MaCa <> OLD.MaCa
     AND (SELECT TrangThai FROM CA_LAM_VIEC WHERE MaCa = NEW.MaCa) = 'DA_DONG' THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'Shift is closed and cannot receive new orders';
  END IF;
END$$

CREATE TRIGGER trg_hoa_don_kiem_tra_them
BEFORE INSERT ON HOA_DON
FOR EACH ROW
BEGIN
  CALL kiem_tra_don_day_du(NEW.MaDon);
  IF (NEW.TrangThai = 'DA_THANH_TOAN') <> (NEW.MaTT IS NOT NULL) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'An invoice is paid exactly when it has a payment';
  END IF;
  IF NEW.MaTT IS NOT NULL AND (SELECT c.TrangThai
                                 FROM DON_HANG d JOIN CA_LAM_VIEC c ON c.MaCa = d.MaCa
                                WHERE d.MaDon = NEW.MaDon) = 'DA_DONG' THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'Shift is closed and cannot receive new payments';
  END IF;
END$$

CREATE TRIGGER trg_hoa_don_kiem_tra_sua
BEFORE UPDATE ON HOA_DON
FOR EACH ROW
BEGIN
  IF (NEW.TrangThai = 'DA_THANH_TOAN') <> (NEW.MaTT IS NOT NULL) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32400,
      MESSAGE_TEXT = 'An invoice is paid exactly when it has a payment';
  END IF;
  IF NEW.MaTT IS NOT NULL AND OLD.MaTT IS NULL AND (SELECT c.TrangThai
                                                      FROM DON_HANG d JOIN CA_LAM_VIEC c ON c.MaCa = d.MaCa
                                                     WHERE d.MaDon = NEW.MaDon) = 'DA_DONG' THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'Shift is closed and cannot receive new payments';
  END IF;
END$$

CREATE TRIGGER trg_mon_kem_truoc_them
BEFORE INSERT ON MON_AN_KEM
FOR EACH ROW
BEGIN
  CALL kiem_tra_mon_kem(NEW.MaMonChinh, NEW.MaMonKem);
END$$

CREATE TRIGGER trg_mon_kem_truoc_sua
BEFORE UPDATE ON MON_AN_KEM
FOR EACH ROW
BEGIN
  CALL kiem_tra_mon_kem(NEW.MaMonChinh, NEW.MaMonKem);
END$$

CREATE TRIGGER trg_mon_an_bo_mon_kem
BEFORE UPDATE ON MON_AN
FOR EACH ROW
BEGIN
  IF OLD.LaMonKem = TRUE AND NEW.LaMonKem = FALSE
     AND EXISTS (SELECT 1 FROM MON_AN_KEM WHERE MaMonKem = OLD.MaMon) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'This item is still attached as a side dish to other items';
  END IF;
END$$

CREATE TRIGGER trg_dung_ban_truoc_xoa
BEFORE DELETE ON DUNG_BAN
FOR EACH ROW
BEGIN
  IF NOT EXISTS (SELECT 1 FROM DUNG_BAN WHERE MaDon = OLD.MaDon AND MaBan <> OLD.MaBan) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'An order must keep at least one table';
  END IF;
END$$

CREATE TRIGGER trg_dung_ban_doi_don
BEFORE UPDATE ON DUNG_BAN
FOR EACH ROW
BEGIN
  IF NEW.MaDon <> OLD.MaDon
     AND NOT EXISTS (SELECT 1 FROM DUNG_BAN WHERE MaDon = OLD.MaDon AND MaBan <> OLD.MaBan) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'An order must keep at least one table';
  END IF;
END$$

CREATE TRIGGER trg_dhma_truoc_xoa
BEFORE DELETE ON DON_HANG_MON_AN
FOR EACH ROW
BEGIN
  IF NOT EXISTS (SELECT 1 FROM DON_HANG_MON_AN WHERE MaDon = OLD.MaDon AND MaMon <> OLD.MaMon) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'An order must keep at least one menu item';
  END IF;
END$$

CREATE TRIGGER trg_dhma_doi_don
BEFORE UPDATE ON DON_HANG_MON_AN
FOR EACH ROW
BEGIN
  IF NEW.MaDon <> OLD.MaDon
     AND NOT EXISTS (SELECT 1 FROM DON_HANG_MON_AN WHERE MaDon = OLD.MaDon AND MaMon <> OLD.MaMon) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'An order must keep at least one menu item';
  END IF;
END$$

CREATE TRIGGER trg_nhom_mon_an_truoc_xoa
BEFORE DELETE ON NHOM_MON_MON_AN
FOR EACH ROW
BEGIN
  IF NOT EXISTS (SELECT 1 FROM NHOM_MON_MON_AN WHERE MaMon = OLD.MaMon AND MaNhom <> OLD.MaNhom) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'A menu item must keep at least one menu group';
  END IF;
END$$

CREATE TRIGGER trg_nhom_mon_an_doi_mon
BEFORE UPDATE ON NHOM_MON_MON_AN
FOR EACH ROW
BEGIN
  IF NEW.MaMon <> OLD.MaMon
     AND NOT EXISTS (SELECT 1 FROM NHOM_MON_MON_AN WHERE MaMon = OLD.MaMon AND MaNhom <> OLD.MaNhom) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'A menu item must keep at least one menu group';
  END IF;
END$$

CREATE TRIGGER trg_nhom_mon_truoc_xoa
BEFORE DELETE ON NHOM_MON
FOR EACH ROW
BEGIN
  IF EXISTS (SELECT 1
               FROM NHOM_MON_MON_AN g
              WHERE g.MaNhom = OLD.MaNhom
                AND NOT EXISTS (SELECT 1 FROM NHOM_MON_MON_AN o
                                 WHERE o.MaMon = g.MaMon AND o.MaNhom <> g.MaNhom)) THEN
    SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 32409,
      MESSAGE_TEXT = 'Menu group is still in use';
  END IF;
END$$

DELIMITER ;