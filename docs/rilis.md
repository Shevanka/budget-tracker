# Panduan rilis

## 1. Buat kunci penandatanganan

Cukup sekali. Simpan kunci dan kata sandinya di tempat aman di luar repositori.

```bash
keytool -genkey -v -keystore budget-tracker.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Buat berkas `android/key.properties`:

```properties
storeFile=../budget-tracker.jks
storePassword=<kata sandi>
keyAlias=upload
keyPassword=<kata sandi>
```

Alamat `storeFile` dihitung dari folder `android`. Kedua berkas sudah ada di `.gitignore`, jadi jangan dipaksa masuk ke Git.

Tanpa `key.properties`, build tetap jalan tetapi memakai kunci debug. Hasilnya bisa dipasang di HP untuk uji coba, tetapi ditolak Google Play.

## 2. Naikkan versi

Ubah `version` di `pubspec.yaml`, misalnya `1.0.1+2`. Angka setelah `+` harus selalu naik.

## 3. Build

```bash
flutter analyze && flutter test
flutter build apk --release        # untuk dibagikan langsung
flutter build appbundle --release  # untuk Google Play
```

Hasilnya ada di `build/app/outputs/`. APK gabungan berukuran sekitar 99 MB karena berisi tiga jenis prosesor. Untuk dibagikan langsung, `flutter build apk --release --split-per-abi` menghasilkan berkas terpisah yang lebih kecil; kebanyakan HP sekarang memakai yang `arm64-v8a`. Jalankan [uji di HP](uji-coba.md#uji-di-hp) dengan hasil build ini sebelum dibagikan.

## 4. Google Play

- [ ] ID aplikasi `com.pongo.budgettracker.budget_tracker` sudah sesuai keinginan. ID tidak bisa diganti setelah rilis pertama.
- [ ] [Kebijakan privasi](kebijakan-privasi.md) sudah dilengkapi dan bisa dibuka lewat tautan publik.
- [ ] Formulir **Data safety** diisi. ML Kit mengirim data diagnostik ke Google, jadi jangan memilih "tidak ada data yang dikumpulkan" sebelum membaca [keterangan dari Google](https://developers.google.com/ml-kit/android-data-disclosure).
- [ ] Alasan memakai Akses Notifikasi dijelaskan di deskripsi aplikasi.
- [ ] Ikon 512×512, gambar fitur 1024×500, dan screenshot dari `docs/images` diunggah.
- [ ] Syarat pengujian untuk akun baru dicek di Play Console.

Nama bank dan e-wallet adalah merek milik pihak lain. Sebutkan hanya sebagai keterangan aplikasi yang didukung, jangan memakai logonya.
