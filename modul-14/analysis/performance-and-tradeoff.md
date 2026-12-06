# Analisis Performa dan Trade-Off (MySQL)

## 1. Tujuan
Membandingkan rencana eksekusi (EXPLAIN) query laporan surat jalan sebelum dan sesudah optimasi, serta menguji sifat ACID transaksi.

## 2. Query yang diuji
Laporan surat jalan yang sudah dikonfirmasi pada November 2026, digabung dengan detail barang keluar dan data toko.

## 3. Hasil EXPLAIN (isi dari tangkapan layar di folder evidence)

| Aspek | Sebelum (query-before.sql) | Sesudah (query-after.sql) |
|---|---|---|
| type (barang_keluar) | (isi) | (isi) |
| possible_keys / key | (isi) | (isi) |
| rows | (isi) | (isi) |
| Extra | (isi) | (isi) |

Bukti: `evidence/explain-before/` dan `evidence/explain-after/`.

## 4. Perubahan yang dilakukan
1. Menambah index gabungan `idx_keluar_status_tanggal (status_konfirmasi, tanggal)`. Kolom `status_konfirmasi` (kondisi `=`) ditempatkan di depan, lalu `tanggal` (kondisi `BETWEEN`), supaya MySQL dapat memakai index untuk kedua kondisi.
2. Mengubah query dari `SELECT *` menjadi hanya kolom yang dibutuhkan dengan fungsi agregat.

Catatan: perbandingan sebelum dan sesudah memuat dua perubahan sekaligus (index dan penulisan ulang query). Untuk menilai pengaruh index saja, jalankan juga query-after.sql sebelum index dibuat dan bandingkan hasil EXPLAIN-nya.

## 5. Pengujian transaksi
| Pengujian | Hasil yang diharapkan | Bukti |
|---|---|---|
| COMMIT | Status SJ-2026-0003 berubah dan tersimpan permanen | `evidence/transaction/` |
| ROLLBACK | Stok kembali ke nilai awal setelah dibatalkan | `evidence/transaction/` |
| Banyak operasi | Header, detail, dan stok berubah bersama dalam satu transaksi | `evidence/transaction/` |

## 6. Trade-off
- Index mempercepat pembacaan dengan filter status dan tanggal, tetapi menambah beban penulisan (INSERT, UPDATE, DELETE pada `barang_keluar`) dan memakai ruang penyimpanan.
- Pada jumlah data kecil, optimizer bisa tetap memilih membaca seluruh tabel, sehingga selisih performa belum terlihat jelas.
- Transaksi menjaga konsistensi data (semua operasi berhasil atau semuanya dibatalkan), tetapi menahan kunci data selama transaksi berjalan.
- Logika stok yang ditangani TRIGGER di MySQL tidak tersedia di TiDB, sehingga harus dipindahkan ke aplikasi saat migrasi.

## 7. Kesimpulan
(Isi setelah hasil EXPLAIN dan pengujian transaksi terisi.)
