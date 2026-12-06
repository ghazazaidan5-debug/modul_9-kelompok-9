-- =====================================================
-- OPTIMASI INDEX
-- Jalankan SETELAH query-before.sql dan SEBELUM query-after.sql
-- =====================================================
USE db_bukuku;

-- Tambah index gabungan: status_konfirmasi (kondisi =) dulu, lalu tanggal (kondisi BETWEEN)
CREATE INDEX idx_keluar_status_tanggal
ON barang_keluar (status_konfirmasi, tanggal);

-- Cek bahwa index sudah terbentuk
SHOW INDEX FROM barang_keluar;
