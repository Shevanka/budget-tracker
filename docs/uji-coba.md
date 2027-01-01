# Panduan uji coba

## Tes otomatis

```bash
flutter analyze
flutter test
```

Semua harus lulus. Tes ini mencakup perhitungan, database, tiap layar, dan tampilan di HP kecil.

Batas hari dan bulan bergantung pada zona waktu, jadi jalankan juga di zona lain (Git Bash, macOS, atau Linux):

```bash
TZ=UTC flutter test
TZ=Asia/Jakarta flutter test
```

## Uji di HP

Hal berikut hanya bisa dipastikan di HP sungguhan. Pasang dengan `flutter run --release`.

### Notifikasi bank

- [ ] Nyalakan **Pantau Bank & E-Wallet** dan beri izin.
- [ ] Bayar nominal kecil, misalnya QRIS Rp 1.000. Transaksi muncul di **Tinjau** dengan jumlah dan nama toko yang benar.
- [ ] Buka dan tutup aplikasi beberapa kali. Transaksi yang sama tetap hanya satu.
- [ ] Terima transfer. Muncul sebagai **pemasukan**.
- [ ] Terima promo atau OTP. Tidak muncul.

Ulangi untuk tiap bank yang Anda pakai. Kalau tidak terdeteksi, kemungkinan nama paketnya berbeda. Lihat nama yang terpasang dengan:

```bash
adb shell pm list packages | grep -i -E "bca|mandiri|livin|bni|wondr|bri|btn|jago|seabank|bsi|cimb|jenius|permata|gojek|ovo|dana|shopee|linkaja|flip"
```

Cocokkan dengan `lib/features/notification_watcher/constants/watched_apps.dart`. Yang paling perlu dicek: Livin' (`id.bmri.livin`), BRImo, dan BTN.

### Pindai struk

- [ ] Foto struk minimarket. Total, tanggal, dan nama toko benar.
- [ ] Foto yang buram. Muncul pesan yang jelas, aplikasi tidak tertutup.

### Peringatan dan pengingat

- [ ] Isi anggaran Rp 100.000, lalu catat Rp 80.000. Satu notifikasi peringatan muncul.
- [ ] Catat lagi sampai lewat Rp 100.000. Satu notifikasi terlampaui muncul.
- [ ] Ketuk notifikasinya saat aplikasi tertutup. Layar anggaran terbuka.
- [ ] Atur **Jam Pengingat** lima menit ke depan, tutup aplikasi, dan tunggu. Pengingat muncul kalau hari itu belum ada pengeluaran.
- [ ] Nyalakan ulang HP sebelum jam pengingat. Pengingat tetap muncul.

### Data

- [ ] Tutup paksa aplikasi, lalu buka lagi. Semua catatan masih ada.
- [ ] Pasang versi baru di atas versi lama. Catatan tetap ada dan kategori bawaan berbahasa Indonesia.
