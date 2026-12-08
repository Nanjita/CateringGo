# Panduan Setup CateringGo di macOS (dari nol sampai aplikasi jalan)

Panduan ini untuk Mac yang belum punya Flutter sama sekali. Targetnya aplikasi Android: dijalankan di emulator atau HP Android. Aplikasi iOS dan macOS tidak dipakai, jadi Xcode lengkap tidak perlu dipasang.

Versi yang dipakai proyek ini:

| Komponen | Versi |
|---|---|
| Flutter | 3.50.1 (channel stable) atau lebih baru |
| Dart | 3.14.0 (ikut Flutter, syarat proyek `^3.14.0`) |
| Android SDK Platform | API 36 |
| Android SDK Build-Tools | 36.0.0 |
| JDK | 21, bawaan Android Studio (tidak perlu memasang JDK sendiri) |
| Gradle, Android Gradle Plugin, Kotlin | 9.5.0, 9.3.1, 2.4.20 (diunduh otomatis saat build pertama) |

Perkiraan ruang disk: di Mac pengembang, Flutter memakai sekitar 2,9 GB, Android SDK sekitar 8 GB, cache Gradle sekitar 6,6 GB, dan Android Studio sekitar 2,9 GB. Siapkan sekitar 20 GB kosong supaya aman. Build pertama juga mengunduh banyak file, jadi butuh internet yang stabil.

## 1. Cek Mac

1. Buka menu Apple, pilih **About This Mac**, lihat bagian **Chip** atau **Processor**. Catat apakah **Apple Silicon** (M1, M2, dst.) atau **Intel**. Ini menentukan file Flutter yang diunduh dan jenis emulator.
2. Dokumentasi Flutter menyebut dukungan untuk Mac Intel (x64) sedang dihentikan secara bertahap. Mac Intel masih memakai bundel Flutter khusus Intel, tetapi rilis Flutter ke depan akan mewajibkan Apple Silicon.
3. Buka aplikasi **Terminal** (Launchpad, cari "Terminal"). Semua perintah di bawah diketik di sana. Shell bawaan macOS adalah zsh.

## 2. Pasang Git dan Command Line Tools

Cek dulu apakah sudah ada:

```bash
git --version
```

Kalau muncul nomor versi, lanjut ke langkah 3. Kalau muncul dialog yang menawarkan pemasangan, atau perintahnya tidak dikenali, jalankan:

```bash
xcode-select --install
```

Klik **Install** pada dialog yang muncul, tunggu sampai selesai, lalu klik **Done**.

## 3. Pasang Flutter SDK

1. Buka halaman resmi https://docs.flutter.dev/install/manual, cari bagian macOS, lalu unduh bundel Flutter sesuai chip Mac (Apple Silicon atau Intel). Pilih versi stable terbaru, minimal 3.50.1.
2. Buat folder `develop` di home, lalu ekstrak. Ganti `<nama-file>` dengan nama file zip yang kamu unduh (cek di folder Downloads):

   ```bash
   mkdir -p ~/develop
   unzip ~/Downloads/<nama-file>.zip -d ~/develop/
   ```

   Hasilnya folder `~/develop/flutter`.
3. Tambahkan Flutter ke PATH. Buka (atau buat) berkas `~/.zprofile`:

   ```bash
   nano ~/.zprofile
   ```

   Tambahkan baris ini di bagian paling bawah:

   ```bash
   export PATH="$HOME/develop/flutter/bin:$PATH"
   ```

   Simpan dengan `Ctrl+O`, `Enter`, lalu keluar dengan `Ctrl+X`.
4. Tutup semua jendela Terminal, lalu buka Terminal baru (PATH hanya terbaca oleh sesi baru).
5. Cek:

   ```bash
   flutter --version
   dart --version
   ```

   Pastikan Flutter berversi 3.50.1 atau lebih baru. Kalau lebih lama, jalankan `flutter upgrade`. Kalau muncul `command not found`, ulangi langkah 3 dan 4, lalu lihat https://docs.flutter.dev/install/troubleshoot.

Kali pertama menjalankan `flutter`, Flutter akan mengunduh beberapa komponen. Itu normal dan hanya terjadi sekali.

## 4. Pasang Android Studio dan komponen SDK

1. Unduh Android Studio versi stable terbaru dari https://developer.android.com/studio, buka berkas `.dmg`, lalu seret Android Studio ke folder **Applications**.
2. Buka Android Studio. Ikuti wizard pertama kali dengan pilihan standar (wizard ini ikut memasang Android SDK).
3. Buka **SDK Manager**: dari layar sambutan pilih **More Actions > SDK Manager**, atau dari proyek yang terbuka pilih **Tools > SDK Manager**.
4. Tab **SDK Platforms**: centang entri pertama dengan **API Level 36**, lalu klik **Apply**.
5. Tab **SDK Tools**: centang semua berikut, lalu klik **Apply**:
   - Android SDK Build-Tools
   - Android SDK Command-line Tools
   - Android Emulator
   - Android SDK Platform-Tools
   - CMake
   - NDK (Side by side)
6. Tunggu unduhan selesai, lalu klik **Finish**.

Soal Java: Android Studio sudah membawa JDK sendiri, dan Flutter memakainya secara otomatis (di Mac pengembang terdeteksi JDK 21 dari Android Studio). Kamu tidak perlu memasang Java terpisah.

## 5. Terima lisensi Android dan cek dengan flutter doctor

```bash
flutter doctor --android-licenses
```

Ketik `y` lalu `Enter` setiap kali diminta, sampai muncul `All SDK package licenses accepted.` Lalu jalankan:

```bash
flutter doctor
```

Yang harus bertanda centang adalah **Flutter** dan **Android toolchain**. Peringatan untuk **Xcode** dan **CocoaPods** boleh diabaikan, karena keduanya hanya dipakai untuk iOS dan macOS. Di Mac pengembang, `flutter doctor` juga menandai Xcode belum lengkap, tetapi aplikasi Android tetap bisa dibuild dan dijalankan.

Kalau Android toolchain bertanda silang, baca pesannya dan lihat https://docs.flutter.dev/install/troubleshoot#android-setup.

## 6. Siapkan perangkat untuk menjalankan aplikasi

Pilih salah satu.

### Opsi A: emulator Android

1. Di Android Studio, buka **Tools > Device Manager** (atau **Virtual Device Manager** dari layar sambutan).
2. Klik **Create Virtual Device** (tombol +).
3. Pada **Form Factor** pilih **Phone**, pilih satu definisi perangkat (misalnya Medium Phone), lalu **Next**.
4. Pilih system image yang cocok dengan chip Mac: image **ARM64** untuk Apple Silicon, image **x86_64** untuk Mac Intel. Pilih **API 36**, unduh kalau belum ada, lalu **Next**.
5. Di **Additional settings > Emulated Performance**, set **Graphics acceleration** ke pilihan yang memuat kata **Hardware**.
6. Klik **Finish**.
7. Di Device Manager, klik ikon **Run** (segitiga) di samping perangkat tadi dan tunggu sampai layar Android muncul.

Bisa juga lewat Terminal:

```bash
flutter emulators
flutter emulators --launch <id-emulator>
```

`<id-emulator>` adalah nama yang tampil di daftar `flutter emulators`, misalnya `Medium_Phone_API_36.0`.

### Opsi B: HP Android

1. Di HP, aktifkan **Developer options** dan **USB debugging**. Letak menunya berbeda tiap merek HP: biasanya buka **Settings > About phone**, ketuk **Build number** 7 kali, lalu cari **Developer options** di Settings.
2. Colok HP ke Mac dengan kabel USB.
3. Kalau HP menampilkan permintaan izin, pilih izinkan komputer ini.

### Cek perangkat terdeteksi

```bash
flutter devices
```

Harus ada minimal satu baris dengan platform `android`. Catat nama atau id perangkatnya (kolom kedua), misalnya `emulator-5554`.

## 7. Ambil proyek dan jalankan

1. Ambil kode proyek:

   ```bash
   cd ~/develop
   git clone https://github.com/Nanjita/CateringGo.git
   cd CateringGo
   ```

2. Unduh dependensi:

   ```bash
   flutter pub get
   ```

3. Jalankan unit test (opsional tapi disarankan). Hasil yang benar berakhir dengan `All tests passed!`:

   ```bash
   flutter test
   ```

4. Jalankan aplikasi di perangkat dari langkah 6. Selalu sebut perangkatnya dengan `-d`:

   ```bash
   flutter run -d <id-perangkat>
   ```

   Contoh: `flutter run -d emulator-5554`.

Build pertama paling lama, karena Gradle, plugin Android, dan Kotlin diunduh dulu. Bisa beberapa menit tergantung internet. Setelah itu aplikasi CateringGo terbuka di perangkat dengan halaman **Beranda**. Data disimpan di database SQLite pada perangkat itu, jadi aplikasi baru yang dipasang di perangkat baru mulai dari data kosong.

Selama `flutter run` berjalan di Terminal: `r` memuat ulang kode (hot reload), `R` memulai ulang aplikasi, `q` menghentikan.

## 8. Membuat APK release (opsional)

```bash
flutter build apk --release
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`. Untuk memasangnya ke emulator atau HP yang tersambung:

```bash
~/Library/Android/sdk/platform-tools/adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Untuk emulator, gunakan `flutter run -d <id-perangkat>` biasa (mode debug). Mode `--release` paling aman dipakai di HP fisik.

## Masalah yang sering muncul

| Gejala | Penyebab dan solusi |
|---|---|
| `flutter: command not found` | PATH belum terbaca. Ulangi langkah 3 poin 3 dan 4, pastikan Terminal baru dibuka. |
| Unduhan terhenti atau sangat lambat (Flutter atau Gradle) | Matikan VPN atau aplikasi tunnel seperti Cloudflare WARP, lalu ulangi perintahnya. Di Mac pengembang, unduhan Gradle dan Flutter macet selama WARP menyala. |
| `flutter run` mengunduh "Web SDK" dan "MacOS SDK" | Terjadi saat `-d` tidak disebut. Hentikan dengan `Ctrl+C`, lalu jalankan ulang dengan `-d <id-perangkat>`. |
| `No devices found` | Emulator belum dinyalakan atau HP belum diizinkan. Nyalakan emulator (langkah 6), lalu jalankan `flutter devices` sampai perangkatnya muncul. |
| `flutter doctor` menandai lisensi belum diterima | Jalankan `flutter doctor --android-licenses` dan terima semuanya. |
| Xcode atau CocoaPods bertanda peringatan | Abaikan untuk Android. Keduanya hanya untuk iOS dan macOS. |
| Build gagal atau berperilaku aneh setelah unduhan terputus | Jalankan `flutter clean`, lalu `flutter pub get` dan `flutter run -d <id-perangkat>` lagi. |

## Sumber

- Instalasi Flutter manual: https://docs.flutter.dev/install/manual
- Setup Android: https://docs.flutter.dev/platform-integration/android/setup
- Pemecahan masalah: https://docs.flutter.dev/install/troubleshoot
