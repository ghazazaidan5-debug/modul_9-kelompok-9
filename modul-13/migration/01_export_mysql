# Jalankan di PowerShell. Ganti host/port/user sesuai MySQL sumber (mis. XAMPP: 127.0.0.1:3306, root).
# Urutan tabel: induk dulu (pabrik, toko_cabang, pengguna, barang), baru transaksi, agar foreign key terpenuhi saat dimuat.
$MYSQL_HOST = "127.0.0.1"; $MYSQL_PORT = 3306; $MYSQL_USER = "root"

mysqldump -h $MYSQL_HOST -P $MYSQL_PORT -u $MYSQL_USER -p `
  --no-create-info --complete-insert --skip-add-locks --skip-lock-tables --skip-disable-keys `
  bukuku pabrik toko_cabang pengguna barang barang_masuk barang_keluar detail_barang_masuk detail_barang_keluar `
  | Out-File -Encoding utf8 data_8_tabel.sql

# Hitung baris sumber untuk validasi (catat ke Lembar Kerja bagian D)
mysql -h $MYSQL_HOST -P $MYSQL_PORT -u $MYSQL_USER -p bukuku -e "
SELECT 'pabrik' t, COUNT(*) n FROM pabrik UNION ALL
SELECT 'toko_cabang', COUNT(*) FROM toko_cabang UNION ALL
SELECT 'pengguna', COUNT(*) FROM pengguna UNION ALL
SELECT 'barang', COUNT(*) FROM barang UNION ALL
SELECT 'barang_masuk', COUNT(*) FROM barang_masuk UNION ALL
SELECT 'barang_keluar', COUNT(*) FROM barang_keluar UNION ALL
SELECT 'detail_barang_masuk', COUNT(*) FROM detail_barang_masuk UNION ALL
SELECT 'detail_barang_keluar', COUNT(*) FROM detail_barang_keluar;"
