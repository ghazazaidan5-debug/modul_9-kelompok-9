-- =====================================================
-- MODUL 13 - STRUKTUR TARGET DI TiDB (NewSQL), proyek BUKUKU
-- 8 tabel yang dimigrasikan: pabrik, toko_cabang, pengguna, barang,
-- barang_masuk, barang_keluar, detail_barang_masuk, detail_barang_keluar.
-- RETUR dan LOG_AKTIVITAS tetap di MySQL.
-- Karena tabel induk (pabrik, toko, pengguna, barang) ikut dipindah,
-- foreign key antar 8 tabel ini dapat dipertahankan di TiDB.
--
-- PENTING: nama kolom di bawah mengikuti ERD. Jika tabel di TiDB Anda sudah ada dan
-- berbeda, jalankan migration/extraction/00_export_schema_tidb.ps1 untuk mengambil DDL
-- asli, lalu pakai hasilnya sebagai isi folder ini.
-- =====================================================
CREATE DATABASE IF NOT EXISTS bukuku DEFAULT CHARACTER SET utf8mb4;
USE bukuku;

-- Periksa lalu aktifkan penegakan CHECK (bergantung versi TiDB)
SHOW VARIABLES LIKE 'tidb_enable_check_constraint';
SET GLOBAL tidb_enable_check_constraint = ON;

CREATE TABLE IF NOT EXISTS pabrik (
  id_pabrik     INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  nama_pabrik   VARCHAR(100) NOT NULL,
  kontak_sales  VARCHAR(100) NOT NULL,
  no_hp         VARCHAR(20)  NOT NULL
);

CREATE TABLE IF NOT EXISTS toko_cabang (
  id_toko       INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  nama_toko     VARCHAR(100) NOT NULL,
  nama_pemilik  VARCHAR(100) NOT NULL,
  alamat        VARCHAR(255) NOT NULL,
  no_hp         VARCHAR(20)  NOT NULL,
  jenis_toko    VARCHAR(30)  NOT NULL,
  status_tempo  TINYINT(1)   NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS pengguna (
  id_pengguna    INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  nama           VARCHAR(100) NOT NULL,
  username       VARCHAR(50)  NOT NULL UNIQUE,
  password_hash  VARCHAR(255) NOT NULL,
  role           ENUM('admin','owner') NOT NULL DEFAULT 'admin'
);

CREATE TABLE IF NOT EXISTS barang (
  id_barang     INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  nama_barang   VARCHAR(100) NOT NULL,
  satuan        VARCHAR(20)  NOT NULL,
  stok_minimal  INT NOT NULL DEFAULT 0,
  jumlah_stok   INT NOT NULL DEFAULT 0,
  stok_rusak    INT NOT NULL DEFAULT 0,
  CONSTRAINT chk_barang_stok CHECK (jumlah_stok >= 0 AND stok_rusak >= 0)
);

CREATE TABLE IF NOT EXISTS barang_masuk (
  id_masuk     BIGINT UNSIGNED PRIMARY KEY AUTO_RANDOM,
  no_nota      VARCHAR(50) NOT NULL UNIQUE,
  tanggal      DATE NOT NULL,
  id_pabrik    INT UNSIGNED NOT NULL,
  id_pengguna  INT UNSIGNED NOT NULL,
  CONSTRAINT fk_bm_pabrik   FOREIGN KEY (id_pabrik)   REFERENCES pabrik(id_pabrik),
  CONSTRAINT fk_bm_pengguna FOREIGN KEY (id_pengguna) REFERENCES pengguna(id_pengguna)
);

CREATE TABLE IF NOT EXISTS detail_barang_masuk (
  id_detail_masuk BIGINT UNSIGNED PRIMARY KEY AUTO_RANDOM,
  id_masuk        BIGINT UNSIGNED NOT NULL,
  id_barang       INT UNSIGNED NOT NULL,
  jumlah          INT UNSIGNED NOT NULL,
  harga_beli      DECIMAL(15,2) NOT NULL,
  CONSTRAINT fk_dm_masuk  FOREIGN KEY (id_masuk)  REFERENCES barang_masuk(id_masuk),
  CONSTRAINT fk_dm_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang)
);

CREATE TABLE IF NOT EXISTS barang_keluar (
  id_keluar         BIGINT UNSIGNED PRIMARY KEY AUTO_RANDOM,
  no_surat_jalan    VARCHAR(50) NOT NULL UNIQUE,
  tanggal           DATE NOT NULL,
  status_konfirmasi TINYINT(1) NOT NULL DEFAULT 0,
  id_toko           INT UNSIGNED NOT NULL,
  id_pengguna       INT UNSIGNED NOT NULL,
  CONSTRAINT fk_bk_toko     FOREIGN KEY (id_toko)     REFERENCES toko_cabang(id_toko),
  CONSTRAINT fk_bk_pengguna FOREIGN KEY (id_pengguna) REFERENCES pengguna(id_pengguna)
);

CREATE TABLE IF NOT EXISTS detail_barang_keluar (
  id_detail_keluar BIGINT UNSIGNED PRIMARY KEY AUTO_RANDOM,
  id_keluar        BIGINT UNSIGNED NOT NULL,
  id_barang        INT UNSIGNED NOT NULL,
  jumlah           INT UNSIGNED NOT NULL,
  harga_jual       DECIMAL(15,2) NOT NULL,
  CONSTRAINT fk_dk_keluar FOREIGN KEY (id_keluar) REFERENCES barang_keluar(id_keluar),
  CONSTRAINT fk_dk_barang FOREIGN KEY (id_barang) REFERENCES barang(id_barang)
);
