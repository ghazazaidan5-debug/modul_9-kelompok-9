-- =====================================================
-- PENGUJIAN TRANSAKSI (ACID)
-- Database: db_bukuku (MySQL)
-- Jalankan tiap pengujian dari START TRANSACTION sampai akhir blok dalam satu sesi.
-- =====================================================
USE db_bukuku;

-- -----------------------------------------------------
-- PENGUJIAN 1: COMMIT (perubahan tersimpan permanen)
-- -----------------------------------------------------
-- Kondisi awal: SJ-2026-0003 statusnya masih 0
SELECT id_keluar, no_surat_jalan, status_konfirmasi
FROM barang_keluar WHERE no_surat_jalan = 'SJ-2026-0003';

START TRANSACTION;
UPDATE barang_keluar SET status_konfirmasi = 1 WHERE no_surat_jalan = 'SJ-2026-0003';
COMMIT;

-- Hasil: tersimpan permanen menjadi 1
SELECT id_keluar, no_surat_jalan, status_konfirmasi
FROM barang_keluar WHERE no_surat_jalan = 'SJ-2026-0003';

-- -----------------------------------------------------
-- PENGUJIAN 2: ROLLBACK (transaksi dibatalkan)
-- -----------------------------------------------------
-- Stok awal Tepung Terigu (id_barang = 1) adalah 5
SELECT id_barang, nama_barang, jumlah_stok FROM barang WHERE id_barang = 1;

START TRANSACTION;
-- Admin salah mengubah stok menjadi 999
UPDATE barang SET jumlah_stok = 999 WHERE id_barang = 1;
-- Cek di dalam transaksi (nilai terlihat 999)
SELECT id_barang, nama_barang, jumlah_stok FROM barang WHERE id_barang = 1;
-- Dibatalkan
ROLLBACK;

-- Hasil: kembali menjadi 5
SELECT id_barang, nama_barang, jumlah_stok FROM barang WHERE id_barang = 1;

-- -----------------------------------------------------
-- PENGUJIAN 3: Transaksi dengan banyak operasi (header + detail + trigger stok)
-- Catatan: stok bertambah otomatis oleh TRIGGER pada tabel detail_barang_masuk di MySQL.
-- -----------------------------------------------------
START TRANSACTION;

-- Catat header nota beli baru
INSERT INTO barang_masuk (no_nota, tanggal, id_pabrik, id_pengguna)
VALUES ('INV-2026-0099', '2026-12-05', 1, 2);

-- Catat rincian: beli 20 sak Tepung Terigu (men-trigger penambahan stok)
INSERT INTO detail_barang_masuk (id_masuk, id_barang, jumlah, harga_beli)
VALUES (LAST_INSERT_ID(), 1, 20, 190000.00);

COMMIT;

-- Hasil: stok Tepung Terigu naik atomik dari 5 menjadi 25
SELECT id_barang, nama_barang, jumlah_stok FROM barang WHERE id_barang = 1;
