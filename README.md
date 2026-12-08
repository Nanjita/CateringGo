# CateringGo - Aplikasi Pesanan Katering

- Nama: Ni Made Nanjita Adelyasari
- NIM: 2401010042

CateringGo adalah aplikasi Android untuk admin usaha katering: mencatat pesanan acara, menghitung biaya, memantau status pesanan, dan merekap jumlah porsi per tanggal untuk belanja bahan. Aplikasi berjalan sepenuhnya offline (data disimpan di SQLite pada perangkat), tanpa login.

## Fitur

- **Beranda**: ringkasan jumlah pesanan per status, total pesanan dan porsi, pendapatan (pesanan Selesai) dan perkiraan pesanan yang belum selesai, serta 5 acara hari ini/terdekat.
- **Pesanan**: tambah, ubah, hapus, dan ubah status (Baru, Dikonfirmasi, Dimasak, Dikirim, Selesai). Daftar diurutkan dari tanggal acara terdekat.
- **Rincian biaya otomatis**: subtotal, diskon, ongkir, total, DP, dan pelunasan langsung berubah saat data diketik.
- **Menu paket**: tambah, ubah, hapus, lengkap dengan foto dari galeri atau kamera. Menu yang masih dipakai pesanan tidak bisa dihapus.
- **Kalender**: tanggal yang ada pesanannya diberi tanda, daftar pesanan tampil di bawah kalender.
- **Rekap porsi**: total porsi per menu dan total keseluruhan untuk satu tanggal.

## Aturan perhitungan

| Komponen | Rumus |
|---|---|
| Subtotal | jumlah porsi x harga per porsi |
| Diskon | 5% dari subtotal jika pesanan 100 porsi atau lebih |
| Ongkir | gratis sampai 5 km, selebihnya Rp3.000 per km (dibulatkan ke atas) |
| Total | subtotal - diskon + ongkir |
| DP | 50% dari total (dibulatkan), pelunasan = total - DP |

Pesanan minimal 20 porsi dan tanggal acara minimal 2 hari dari hari ini. Harga per porsi disalin ke pesanan saat disimpan, sehingga perubahan harga menu tidak mengubah total pesanan lama.

## Teknologi

- Flutter 3.50.1 (stable), Dart 3.14
- State management: provider
- Navigasi: go_router
- Database: sqflite
- Paket lain: table_calendar, image_picker, path_provider, path, intl

## Cara menjalankan

Belum pernah memasang Flutter di Mac? Ikuti panduan lengkap dari nol di [SETUP.md](SETUP.md). Ringkasan di bawah untuk yang sudah punya Flutter dan Android Studio.

Kebutuhan:

- Flutter SDK 3.50.1 atau lebih baru (cek dengan `flutter --version`)
- Android SDK (lewat Android Studio) dan lisensinya sudah diterima: `flutter doctor --android-licenses`
- Emulator Android atau HP Android dengan USB debugging aktif

Langkah:

```bash
# 1. Ambil dependensi
flutter pub get

# 2. Jalankan unit test
flutter test

# 3. Jalankan aplikasi di emulator / HP
flutter run

# 4. Buat APK release
flutter build apk --release
```

File APK hasil build ada di `build/app/outputs/flutter-apk/app-release.apk`.

Build Android pertama kali mengunduh dependensi Gradle, jadi butuh koneksi internet dan waktu beberapa menit. Jika unduhan macet, coba matikan VPN lalu jalankan ulang.

## Struktur folder

```
lib/
  models/      menu_paket.dart, pesanan.dart
  services/    database_service.dart, foto_service.dart, aturan_pesanan.dart
  providers/   menu_provider.dart, pesanan_provider.dart
  screens/     halaman-halaman aplikasi
  widgets/     komponen tampilan yang dipakai bersama
  utils/       format rupiah, tanggal, dan jarak
test/          unit test
```

## Screenshot

| Daftar Pesanan | Form Pesanan |
|---|---|
| ![Daftar Pesanan](docs/screenshots/01-daftar-pesanan.png) | ![Form Pesanan](docs/screenshots/02-form-pesanan.png) |

| Kalender | Rekap Porsi |
|---|---|
| ![Kalender](docs/screenshots/03-kalender.png) | ![Rekap Porsi](docs/screenshots/04-rekap-porsi.png) |

| Daftar Menu | Beranda |
|---|---|
| ![Daftar Menu](docs/screenshots/05-daftar-menu.png) | ![Beranda](docs/screenshots/00-beranda.png) |

## Sumber foto contoh

Foto menu pada screenshot hanya data contoh, diambil dari Wikimedia Commons:

- [Set menu Ayam Bakar Tempe Tahu](https://commons.wikimedia.org/wiki/File:Set_menu_Ayam_Bakar_Tempe_Tahu.jpg) oleh christian r from Jakarta, lisensi CC BY-SA 2.0
- [Beef Rendang](https://commons.wikimedia.org/wiki/File:Beef_Rendang..JPG) oleh Miansari66, lisensi CC0
- [Nasi Tumpeng](https://commons.wikimedia.org/wiki/File:Nasi_Tumpeng.jpg) oleh brother-harahap, lisensi CC BY 2.0
