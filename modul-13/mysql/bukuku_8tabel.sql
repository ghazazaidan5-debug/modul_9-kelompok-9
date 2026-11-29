-- ============================================================
-- BUKUKU - MIGRASI FASE MINGGU 1 (8 TABEL INTI, TANPA VIEW)
-- Target DBMS: NewSQL TiDB
-- ============================================================

CREATE DATABASE IF NOT EXISTS db_bukuku_tidb;
USE db_bukuku_tidb;

-- ------------------------------------------------------------
-- 1. TABEL MASTER (INDUK)
-- ------------------------------------------------------------

CREATE TABLE `pengguna` (
  `id_pengguna` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nama` VARCHAR(100) NOT NULL,
  `role` ENUM('ADMIN_GUDANG', 'OWNER') NOT NULL,
  `username` VARCHAR(50) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`id_pengguna`),
  UNIQUE KEY `uq_pengguna_username` (`username`)
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `pabrik` (
  `id_pabrik` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nama_pabrik` VARCHAR(100) NOT NULL,
  `kontak_sales` VARCHAR(100) DEFAULT NULL,
  `no_hp` VARCHAR(20) DEFAULT NULL,
  PRIMARY KEY (`id_pabrik`)
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `toko_cabang` (
  `id_toko` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nama_toko` VARCHAR(100) NOT NULL,
  `nama_pemilik` VARCHAR(100) DEFAULT NULL,
  `alamat` VARCHAR(255) DEFAULT NULL,
  `no_hp` VARCHAR(20) DEFAULT NULL,
  `jenis_toko` VARCHAR(50) DEFAULT NULL,
  `status_tempo` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id_toko`)
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `barang` (
  `id_barang` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nama_barang` VARCHAR(100) NOT NULL,
  `satuan` VARCHAR(30) NOT NULL,
  `stok_minimal` INT UNSIGNED NOT NULL DEFAULT 0,
  `jumlah_stok` INT UNSIGNED NOT NULL DEFAULT 0,
  `stok_rusak` INT UNSIGNED NOT NULL DEFAULT 0,
  `spesifikasi` JSON DEFAULT NULL,
  `kemasan_teks` VARCHAR(30) GENERATED ALWAYS AS (JSON_UNQUOTE(JSON_EXTRACT(`spesifikasi`, '$.kemasan'))) STORED,
  PRIMARY KEY (`id_barang`),
  UNIQUE KEY `uq_barang_nama` (`nama_barang`),
  KEY `idx_barang_kemasan` (`kemasan_teks`)
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 2. TABEL TRANSAKSI (HIGH-WRITE MENGGUNAKAN AUTO_RANDOM)
-- ------------------------------------------------------------

CREATE TABLE `barang_masuk` (
  `id_masuk` BIGINT UNSIGNED NOT NULL AUTO_RANDOM,
  `no_nota` VARCHAR(50) NOT NULL,
  `tanggal` DATE NOT NULL,
  `id_pabrik` INT UNSIGNED NOT NULL,
  `id_pengguna` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id_masuk`),
  UNIQUE KEY `uq_masuk_no_nota` (`no_nota`),
  KEY `idx_masuk_tanggal` (`tanggal`),
  CONSTRAINT `fk_masuk_pabrik` FOREIGN KEY (`id_pabrik`) REFERENCES `pabrik` (`id_pabrik`),
  CONSTRAINT `fk_masuk_pengguna` FOREIGN KEY (`id_pengguna`) REFERENCES `pengguna` (`id_pengguna`)
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `detail_barang_masuk` (
  `id_detail_masuk` BIGINT UNSIGNED NOT NULL AUTO_RANDOM,
  `id_masuk` BIGINT UNSIGNED NOT NULL,
  `id_barang` INT UNSIGNED NOT NULL,
  `jumlah` INT UNSIGNED NOT NULL,
  `harga_beli` DECIMAL(15,2) UNSIGNED NOT NULL,
  PRIMARY KEY (`id_detail_masuk`),
  UNIQUE KEY `uq_dmasuk_masuk_barang` (`id_masuk`, `id_barang`),
  KEY `idx_dmasuk_barang` (`id_barang`),
  CONSTRAINT `fk_dmasuk_masuk` FOREIGN KEY (`id_masuk`) REFERENCES `barang_masuk` (`id_masuk`),
  CONSTRAINT `fk_dmasuk_barang` FOREIGN KEY (`id_barang`) REFERENCES `barang` (`id_barang`)
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `barang_keluar` (
  `id_keluar` BIGINT UNSIGNED NOT NULL AUTO_RANDOM,
  `no_surat_jalan` VARCHAR(50) NOT NULL,
  `tanggal` DATE NOT NULL,
  `status_konfirmasi` TINYINT(1) NOT NULL DEFAULT 0,
  `id_toko` INT UNSIGNED NOT NULL,
  `id_pengguna` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id_keluar`),
  UNIQUE KEY `uq_keluar_no_surat` (`no_surat_jalan`),
  KEY `idx_keluar_tanggal` (`tanggal`),
  CONSTRAINT `fk_keluar_toko` FOREIGN KEY (`id_toko`) REFERENCES `toko_cabang` (`id_toko`),
  CONSTRAINT `fk_keluar_pengguna` FOREIGN KEY (`id_pengguna`) REFERENCES `pengguna` (`id_pengguna`)
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `detail_barang_keluar` (
  `id_detail_keluar` BIGINT UNSIGNED NOT NULL AUTO_RANDOM,
  `id_keluar` BIGINT UNSIGNED NOT NULL,
  `id_barang` INT UNSIGNED NOT NULL,
  `jumlah` INT UNSIGNED NOT NULL,
  `harga_jual` DECIMAL(15,2) UNSIGNED NOT NULL,
  PRIMARY KEY (`id_detail_keluar`),
  UNIQUE KEY `uq_dkeluar_keluar_barang` (`id_keluar`, `id_barang`),
  KEY `idx_dkeluar_barang` (`id_barang`),
  CONSTRAINT `fk_dkeluar_keluar` FOREIGN KEY (`id_keluar`) REFERENCES `barang_keluar` (`id_keluar`),
  CONSTRAINT `fk_dkeluar_barang` FOREIGN KEY (`id_barang`) REFERENCES `barang` (`id_barang`)
) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 3. PENGISIAN DATA DUMMY (SESUAI STUDI KASUS BUKUKU)
-- ------------------------------------------------------------

INSERT INTO `pengguna` (`id_pengguna`, `nama`, `role`, `username`, `password_hash`) VALUES
(1, 'Budi Santoso', 'OWNER', 'owner', 'HASH_OWNER_123'),
(2, 'Sari Wulandari', 'ADMIN_GUDANG', 'admin1', 'HASH_ADMIN_123');

INSERT INTO `pabrik` (`id_pabrik`, `nama_pabrik`, `kontak_sales`, `no_hp`) VALUES
(1, 'PT Sumber Pangan Nusantara', 'Pak Rudi', '0812-0000-0001'),
(2, 'CV Kecap Jaya Abadi', 'Bu Lilis', '0812-0000-0002'),
(3, 'UD Bawang Emas', 'Pak Hendra', '0812-0000-0003'),
(4, 'PT Rasa Gurih Makmur', 'Bu Dewi', '0812-0000-0004');

INSERT INTO `toko_cabang` (`id_toko`, `nama_toko`, `nama_pemilik`, `alamat`, `no_hp`, `jenis_toko`, `status_tempo`) VALUES
(1, 'Toko Sumber Rejeki', 'Bu Siti', 'Jl. Kenanga No. 5, Madiun', '0813-0000-0001', 'Toko Kelontong', 0),
(2, 'Warung Barokah', 'Pak Slamet', 'Jl. Melati No. 12, Madiun', '0813-0000-0002', 'Warung', 1),
(3, 'Toko Maju Jaya', 'Pak Anton', 'Jl. Pahlawan No. 21, Magetan', '0813-0000-0003', 'Toko Kelontong', 0);

INSERT INTO `barang` (`id_barang`, `nama_barang`, `satuan`, `stok_minimal`, `jumlah_stok`, `stok_rusak`, `spesifikasi`) VALUES
(1, 'Tepung Terigu 25 kg', 'sak', 20, 5, 0, '{"merek": "Tepung Rejeki", "berat_kg": 25, "kadar_protein": "13%", "kemasan": "karung"}'),
(2, 'Kecap Asin 620 ml', 'karton', 15, 25, 3, '{"volume_ml": 620, "isi_per_karton": 12, "bahan": "kedelai", "kemasan": "botol", "label": ["Halal"]}'),
(3, 'Bawang Goreng 500 g', 'dus', 10, 27, 0, '{"berat_gram": 500, "isi_per_dus": 20, "masa_simpan_bulan": 6, "kemasan": "plastik"}'),
(4, 'Penyedap Rasa Ayam', 'karton', 12, 30, 0, '{"rasa": "ayam", "berat_gram": 250, "isi_per_karton": 10, "kemasan": "plastik", "label": ["Halal", "BPOM"]}');

-- Catatan: id_masuk dan id_keluar diisi eksplisit agar tetap sinkron dengan tabel detail pada data migrasi awal
INSERT INTO `barang_masuk` (`id_masuk`, `no_nota`, `tanggal`, `id_pabrik`, `id_pengguna`) VALUES
(1, 'INV-2026-0001', '2026-11-02', 1, 2),
(2, 'INV-2026-0002', '2026-11-03', 2, 2),
(3, 'INV-2026-0003', '2026-11-04', 3, 2),
(4, 'INV-2026-0004', '2026-11-05', 4, 2),
(5, 'INV-2026-0005', '2026-11-09', 1, 2);

INSERT INTO `detail_barang_masuk` (`id_masuk`, `id_barang`, `jumlah`, `harga_beli`) VALUES
(1, 1, 100, 185000.00),
(2, 2, 60, 210000.00),
(3, 3, 40, 320000.00),
(4, 4, 50, 275000.00),
(5, 1, 50, 190000.00);

INSERT INTO `barang_keluar` (`id_keluar`, `no_surat_jalan`, `tanggal`, `status_konfirmasi`, `id_toko`, `id_pengguna`) VALUES
(1, 'SJ-2026-0001', '2026-11-06', 1, 1, 2),
(2, 'SJ-2026-0002', '2026-11-07', 1, 2, 2),
(3, 'SJ-2026-0003', '2026-11-10', 0, 3, 2);

INSERT INTO `detail_barang_keluar` (`id_keluar`, `id_barang`, `jumlah`, `harga_jual`) VALUES
(1, 1, 30, 205000.00),
(1, 2, 20, 235000.00),
(2, 1, 25, 205000.00),
(2, 3, 15, 350000.00),
(3, 2, 10, 235000.00),
(3, 4, 20, 300000.00),
(3, 1, 90, 210000.00);
