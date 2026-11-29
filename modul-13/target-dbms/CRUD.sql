USE bukuku;
SET @@allow_auto_random_explicit_insert = true; 

-- CREATE: barang masuk baru + detail + tambah stok di BARANG (satu transaksi)
START TRANSACTION;
INSERT INTO barang_masuk (id_masuk, no_nota, tanggal, id_pabrik, id_pengguna)
VALUES (900001, 'INV-2026-TEST1', '2026-11-28', 1, 2);
INSERT INTO detail_barang_masuk (id_masuk, id_barang, jumlah, harga_beli)
VALUES (900001, 1, 10, 230000.00);
UPDATE barang SET jumlah_stok = jumlah_stok + 10 WHERE id_barang = 1;
COMMIT;

-- READ: stok dan riwayat nota (JOIN tiga tabel, termasuk master di TiDB)
SELECT id_barang, nama_barang, jumlah_stok FROM barang;
SELECT bm.no_nota, bm.tanggal, p.nama_pabrik, b.nama_barang, d.jumlah, d.harga_beli
FROM barang_masuk bm
JOIN pabrik p ON p.id_pabrik = bm.id_pabrik
JOIN detail_barang_masuk d ON d.id_masuk = bm.id_masuk
JOIN barang b ON b.id_barang = d.id_barang
ORDER BY bm.tanggal DESC;

-- UPDATE: koreksi jumlah pada detail dan stok (satu transaksi)
START TRANSACTION;
UPDATE detail_barang_masuk SET jumlah = 8 WHERE id_masuk = 900001 AND id_barang = 1;
UPDATE barang SET jumlah_stok = jumlah_stok - 2 WHERE id_barang = 1;
COMMIT;

-- DELETE: batalkan nota uji dan kembalikan stok
START TRANSACTION;
UPDATE barang SET jumlah_stok = jumlah_stok - 8 WHERE id_barang = 1;
DELETE FROM detail_barang_masuk WHERE id_masuk = 900001;
DELETE FROM barang_masuk WHERE id_masuk = 900001;
COMMIT;
