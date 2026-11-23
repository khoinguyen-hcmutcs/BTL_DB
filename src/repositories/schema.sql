CREATE DATABASE IF NOT EXISTS restaurant_db;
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
-- -----------------------------------------------------
CREATE TABLE QUAN_LY (
  MaNV       INT PRIMARY KEY,
  CapQuanLy  TINYINT NOT NULL DEFAULT 1,
  CONSTRAINT fk_ql_nv FOREIGN KEY (MaNV)
    REFERENCES NHAN_VIEN (MaNV)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- KHU_VUC
-- -----------------------------------------------------
CREATE TABLE KHU_VUC (
  MaKV       INT AUTO_INCREMENT PRIMARY KEY,
  TenKhuVuc  VARCHAR(100) NOT NULL,
  MaQuanLy   INT NOT NULL,
  CONSTRAINT fk_kv_ql FOREIGN KEY (MaQuanLy)
    REFERENCES QUAN_LY (MaNV)
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- BAN
-- -----------------------------------------------------
CREATE TABLE BAN (
  MaBan      INT AUTO_INCREMENT PRIMARY KEY,
  TenBan     VARCHAR(50) NOT NULL,
  TrangThai  VARCHAR(20) NOT NULL, -- xem sét đặt DEFAULT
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
-- -----------------------------------------------------
CREATE TABLE MON_AN (
  MaMon        INT AUTO_INCREMENT PRIMARY KEY,
  TenMon       VARCHAR(150)  NOT NULL,
  GiaNiemYet   DECIMAL(12,2) NOT NULL CHECK(GiaNiemYet >= 0),
  TrangThai    VARCHAR(20)   NOT NULL, -- xem sét đặt DEFAULT
  MaMonChinh   INT NULL,
  CONSTRAINT fk_mon_monchinh FOREIGN KEY (MaMonChinh)
    REFERENCES MON_AN (MaMon)
    ON DELETE SET NULL ON UPDATE CASCADE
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

-- -----------------------------------------------------
-- CA_LAM_VIEC
-- -----------------------------------------------------
CREATE TABLE CA_LAM_VIEC (
  MaCa        INT AUTO_INCREMENT PRIMARY KEY,
  TienDauCa   DECIMAL(12,2) NOT NULL DEFAULT 0,
  TrangThai   VARCHAR(20)   NOT NULL,  -- xem sét đặt DEFAULT
  MaNVMoCa    INT NOT NULL,
  GioMo       DATETIME NOT NULL,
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
-- PHUONG_THUC_TT
-- -----------------------------------------------------
CREATE TABLE PHUONG_THUC_TT (
  MaPT         INT AUTO_INCREMENT PRIMARY KEY,
  TenPT        VARCHAR(50) NOT NULL,
  LaTrucTuyen  BOOLEAN NOT NULL DEFAULT FALSE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- THANH_TOAN
-- -----------------------------------------------------
CREATE TABLE THANH_TOAN (
  MaTT          INT AUTO_INCREMENT PRIMARY KEY,
  ThoiDiem      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  SoTien        DECIMAL(12,2) NOT NULL CHECK(SoTien >= 0),
  TrangThai     VARCHAR(20)   NOT NULL, -- xem sét đặt DEFAULT
  TienKhachDua  DECIMAL(12,2) NULL,
  TienThua      DECIMAL(12,2) NULL,
  MaPT          INT NOT NULL,
  CONSTRAINT fk_tt_pt FOREIGN KEY (MaPT)
    REFERENCES PHUONG_THUC_TT (MaPT)
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- DON_HANG
-- -----------------------------------------------------
CREATE TABLE DON_HANG (
  MaDon      INT AUTO_INCREMENT PRIMARY KEY,
  GioTao     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  TrangThai  VARCHAR(20)  NOT NULL, -- xem sét đặt DEFAULT
  GhiChu     VARCHAR(255) NULL,
  MaCa       INT NOT NULL,
  MaNVLap    INT NOT NULL,
  CONSTRAINT fk_don_ca FOREIGN KEY (MaCa)
    REFERENCES CA_LAM_VIEC (MaCa)
    ON UPDATE CASCADE,
  CONSTRAINT fk_don_nv FOREIGN KEY (MaNVLap)
    REFERENCES NHAN_VIEN (MaNV)
    ON UPDATE CASCADE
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

-- DON_HANG <-> MON_AN
CREATE TABLE DON_HANG_MON_AN (
  MaDon  INT NOT NULL,
  MaMon  INT NOT NULL,
  PRIMARY KEY (MaDon, MaMon),
  CONSTRAINT fk_dhma_don FOREIGN KEY (MaDon)
    REFERENCES DON_HANG (MaDon)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_dhma_mon FOREIGN KEY (MaMon)
    REFERENCES MON_AN (MaMon)
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- HOA_DON - 1:1 DON_HANG
-- -----------------------------------------------------
CREATE TABLE HOA_DON (
  MaDon        INT PRIMARY KEY,
  ThoiDiemLap  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  TrangThai    VARCHAR(20) NOT NULL, -- xem sét đặt DEFAULT
  MaTT         INT NULL,
  CONSTRAINT fk_hd_don FOREIGN KEY (MaDon)
    REFERENCES DON_HANG (MaDon)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_hd_tt FOREIGN KEY (MaTT)
    REFERENCES THANH_TOAN (MaTT)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;