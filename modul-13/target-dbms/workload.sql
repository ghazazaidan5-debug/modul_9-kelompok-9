USE bukuku;
SET @@allow_auto_random_explicit_insert = true;

-- ===== WORKLOAD 1: pengiriman barang ke toko (transaksi ACID, stok tidak boleh minus) =====
-- Ganti id_barang=1, id_toko=1, id_pengguna=2 dan jumlah sesuai data Anda. Jalankan satu sorotan.
START TRANSACTION;
SELECT jumlah_stok FROM barang WHERE id_barang = 1 FOR UPDATE;   -- kunci baris stok
INSERT INTO barang_keluar (id_keluar, no_surat_jalan, tanggal, status_konfirmasi, id_toko, id_pengguna)
VALUES (900101, 'SJ-2026-UJI1', '2026-11-28', 1, 1, 2);
INSERT INTO detail_barang_keluar (id_keluar, id_barang, jumlah, harga_jual)
VALUES (900101, 1, 5, 245000.00);
UPDATE barang SET jumlah_stok = jumlah_stok - 5 WHERE id_barang = 1 AND jumlah_stok >= 5;
SELECT ROW_COUNT();   -- 1 = berhasil, 0 = stok tidak cukup (lalu ROLLBACK)
COMMIT;

-- ===== WORKLOAD 2: uji penolakan stok minus (harus gagal oleh CHECK) =====
START TRANSACTION;
UPDATE barang SET jumlah_stok = jumlah_stok - 999999 WHERE id_barang = 1;
ROLLBACK;
SELECT id_barang, jumlah_stok FROM barang WHERE id_barang = 1;   -- nilai tidak berubah

-- ===== WORKLOAD 3: uji foreign key (harus gagal: toko tidak ada) =====
INSERT INTO barang_keluar (no_surat_jalan, tanggal, status_konfirmasi, id_toko, id_pengguna)
VALUES ('SJ-2026-GAGAL', '2026-11-28', 0, 99999, 2);

-- ===== WORKLOAD 4: laporan penjualan per toko per bulan (JOIN 4 tabel) =====
SELECT DATE_FORMAT(k.tanggal,'%Y-%m') AS bulan, t.nama_toko, b.nama_barang,
       SUM(d.jumlah) AS total_qty, SUM(d.jumlah*d.harga_jual) AS total_penjualan
FROM barang_keluar k
JOIN toko_cabang t ON t.id_toko = k.id_toko
JOIN detail_barang_keluar d ON d.id_keluar = k.id_keluar
JOIN barang b ON b.id_barang = d.id_barang
GROUP BY bulan, t.nama_toko, b.nama_barang ORDER BY bulan, t.nama_toko;

-- ===== VALIDASI 1: jumlah baris (bandingkan dengan hasil di MySQL) =====
SELECT 'pabrik' t, COUNT(*) n FROM pabrik UNION ALL
SELECT 'toko_cabang', COUNT(*) FROM toko_cabang UNION ALL
SELECT 'pengguna', COUNT(*) FROM pengguna UNION ALL
SELECT 'barang', COUNT(*) FROM barang UNION ALL
SELECT 'barang_masuk', COUNT(*) FROM barang_masuk UNION ALL
SELECT 'barang_keluar', COUNT(*) FROM barang_keluar UNION ALL
SELECT 'detail_barang_masuk', COUNT(*) FROM detail_barang_masuk UNION ALL
SELECT 'detail_barang_keluar', COUNT(*) FROM detail_barang_keluar;

-- ===== VALIDASI 2: total nilai (bandingkan dengan MySQL) =====
SELECT SUM(jumlah) AS total_masuk, SUM(jumlah*harga_beli) AS nilai_beli FROM detail_barang_masuk;
SELECT SUM(jumlah) AS total_keluar, SUM(jumlah*harga_jual) AS nilai_jual FROM detail_barang_keluar;

-- ===== VALIDASI 3: tidak ada data anak tanpa induk =====
SELECT COUNT(*) AS detail_tanpa_induk FROM detail_barang_masuk d
LEFT JOIN barang_masuk m ON m.id_masuk = d.id_masuk WHERE m.id_masuk IS NULL;
