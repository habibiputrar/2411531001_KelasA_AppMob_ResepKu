# ResepKu

<img src="assets/images/logo.png" alt="Logo ResepKu" width="110">

ResepKu adalah aplikasi Flutter untuk mencari resep, membaca bahan dan langkah memasak, serta menyimpan resep favorit. Project ini dikembangkan dalam Praktikum Aplikasi Mobile, Universitas Andalas.

Branch **`final`** adalah branch utama repository. Versi ini memuat hasil Praktikum Pertemuan 10: login Firebase, animasi perpindahan foto resep, animasi favorit, dan APK rilis **1.0.0+10**, dengan fitur praktikum sebelumnya tetap dipertahankan. Kode per pertemuan tetap tersedia pada branch masing-masing, termasuk [`pertemuan-10`](https://github.com/habibiputrar/2411531001_KelasA_AppMob_ResepKu/tree/pertemuan-10).

## Unduh APK

APK tersedia di [GitHub Releases Praktikum 10](https://github.com/habibiputrar/2411531001_KelasA_AppMob_ResepKu/releases/tag/praktikum-10-v1.0.0).

| Perangkat | Unduhan |
| --- | --- |
| HP Android ARM 64-bit | [app-arm64-v8a-release.apk](https://github.com/habibiputrar/2411531001_KelasA_AppMob_ResepKu/releases/download/praktikum-10-v1.0.0/app-arm64-v8a-release.apk) |
| HP Android ARM 32-bit | [app-armeabi-v7a-release.apk](https://github.com/habibiputrar/2411531001_KelasA_AppMob_ResepKu/releases/download/praktikum-10-v1.0.0/app-armeabi-v7a-release.apk) |
| Emulator Android x86_64 | [app-x86_64-release.apk](https://github.com/habibiputrar/2411531001_KelasA_AppMob_ResepKu/releases/download/praktikum-10-v1.0.0/app-x86_64-release.apk) |

Untuk kebanyakan HP Android modern, gunakan APK **arm64-v8a**. Unduh file, buka di HP, lalu ikuti petunjuk pemasangan Android. Setelah aplikasi terbuka, pilih **Daftar** untuk membuat akun dengan email dan password sendiri.

APK disimpan sebagai aset release, bukan sebagai file dalam branch kode.

## Identitas

| Keterangan | Data |
| --- | --- |
| Nama | Habibi Putra Rizqullah |
| NIM | 2411531001 |
| Kelas | A |
| Mata kuliah | Praktikum Aplikasi Mobile (DIF61145) |
| Universitas | Universitas Andalas |

Footer aplikasi: **2411531001 • Habibi Putra Rizqullah**.

## Fitur

- Daftar resep dari DummyJSON dengan loading, pesan error, tombol coba lagi, dan refresh.
- Pencarian resep, filter cuisine, serta pilihan tampilan list dan grid.
- Form tambah resep, ubah nama resep, dan hapus resep melalui REST API.
- Favorit di SQLite, dilengkapi thumbnail, badge, catatan pribadi, pilihan urutan, dan penghitung berapa kali resep dimasak.
- Hapus favorit dengan geser dan hapus semua favorit melalui dialog konfirmasi.
- Mode gelap dan pilihan tampilan yang tersimpan setelah aplikasi dibuka ulang.
- Detail resep dengan SliverAppBar, pengaturan porsi, bahan, dan langkah memasak.
- Daftar akun, masuk, keluar, sesi login tersimpan, dan permintaan reset password melalui Firebase Authentication.
- Animasi Hero pada foto resep di list dan grid, serta AnimatedSwitcher pada ikon favorit.
- Ketuk dua kali foto detail untuk menambahkan favorit dengan animasi hati. Ketukan berikutnya tidak menghapus favorit.

### Batas penyimpanan data

Operasi POST, PUT, dan DELETE di DummyJSON merupakan **simulasi**. Respons berhasil tidak berarti perubahan tersimpan permanen di server.

Favorit dan catatan disimpan **secara lokal pada perangkat**. Pada branch ini, dua akun yang bergantian masuk di perangkat yang sama memakai daftar favorit lokal yang sama. Bonus penyimpanan favorit per akun melalui Cloud Firestore belum diterapkan.

Data resep favorit dapat dibaca tanpa internet. Ketersediaan foto saat offline bergantung pada cache gambar. Daftar resep dari API dan proses autentikasi yang membutuhkan server tetap memerlukan koneksi internet.

## Alat dan teknologi

- Flutter dan Dart.
- Provider untuk state favorit dan pengaturan.
- `http` untuk komunikasi dengan DummyJSON.
- `cached_network_image` untuk gambar resep.
- `shared_preferences` dengan SharedPreferencesAsync untuk pengaturan.
- `sqflite` dan `path` untuk database lokal.
- `firebase_core` dan `firebase_auth` untuk autentikasi.
- `flutter_launcher_icons` untuk ikon aplikasi.
- `flutter_test`, SQLite FFI, dan objek tiruan untuk pengujian tanpa API langsung.
- Font Poppins dan aset logo ResepKu.

## Menjalankan project

Lingkungan pengembangan yang dipakai adalah **Flutter 3.47.2** dan **Dart 3.13.2**. Batas SDK Dart dalam project adalah `^3.13.2`. Siapkan Android SDK serta emulator atau HP Android dengan USB debugging aktif.

```bash
git clone --branch final --single-branch https://github.com/habibiputrar/2411531001_KelasA_AppMob_ResepKu.git
cd 2411531001_KelasA_AppMob_ResepKu
flutter pub get
flutter devices
flutter run
```

Jika tersedia beberapa perangkat, pilih perangkat Android. Konfigurasi Firebase pada branch ini baru disiapkan untuk **Android**. Folder platform lain tetap ada, tetapi aplikasi belum disiapkan untuk dijalankan pada iOS, web, atau desktop.

### Konfigurasi Firebase

Konfigurasi klien Android tersedia di `android/app/google-services.json` dan `lib/firebase_options.dart`. Method Email/Password digunakan untuk masuk dan mendaftar.

Jika memakai project Firebase sendiri, aktifkan **Authentication → Sign-in method → Email/Password**. Siapkan Firebase CLI dan FlutterFire CLI, lalu jalankan dari folder project:

```bash
flutterfire configure --platforms=android
```

Pilih project Firebase milik sendiri. Setelah konfigurasi plugin berubah, hentikan aplikasi dan jalankan ulang, bukan hanya hot reload. Password akun, token login, dan kredensial admin tidak disimpan dalam source code.

## Build APK rilis

Build rilis menggunakan keystore pribadi melalui `android/key.properties`. Keystore dan file properti tersebut tidak disertakan dalam repository.

Siapkan keystore lokal, lalu isi `android/key.properties` sesuai lokasi file dan alias yang digunakan. Contoh berikut hanya menunjukkan format, bukan kredensial project:

```properties
storeFile=C:/lokasi/keystore/resepku-upload-keystore.jks
storePassword=PASSWORD_KEYSTORE_ANDA
keyAlias=upload
keyPassword=PASSWORD_ALIAS_ANDA
```

Setelah konfigurasi signing tersedia, jalankan:

```bash
flutter build apk --release --split-per-abi
```

Hasil build berada di `build/app/outputs/flutter-apk/`. APK final untuk ARM 32-bit, ARM 64-bit, dan x86_64 telah dibangun dan diverifikasi tanda tangannya. Izin INTERNET sudah ada pada manifest utama Android.

## Pengujian

```bash
flutter analyze
flutter test
```

Hasil pemeriksaan kode Praktikum 10: **tidak ada masalah pada `flutter analyze` dan seluruh 46 test lulus**. Cakupannya meliputi autentikasi dengan FakeAuthService, reset password, animasi favorit, model, database dan migrasi, pengaturan, serta regresi fitur praktikum sebelumnya.

APK rilis juga diuji pada emulator **Medium Phone API 37** untuk alur daftar, masuk, sesi tersimpan, logout, password salah, navigasi list/grid, dan favorit saat mode pesawat. Pengujian APK pada HP fisik belum dilakukan. Permintaan reset password berhasil diproses, tetapi penerimaan email di kotak masuk belum diverifikasi.

## Struktur utama

```text
lib/
├── data/                 # Kontrak penyimpanan dan database favorit
├── models/               # Recipe dan Favorite
├── pages/                # Halaman aplikasi, LoginPage, dan AuthGate
├── providers/            # State favorit dan pengaturan
├── services/             # RecipeService dan AuthService
├── widgets/              # Kartu resep, Hero, footer, dan dialog
├── firebase_options.dart # Konfigurasi klien Firebase
└── main.dart             # Inisialisasi Firebase, penyimpanan, dan Provider
assets/                   # Logo, ikon, gambar, dan font
test/                     # Unit test, widget test, fixture, dan fake
android/                  # Konfigurasi Android dan signing rilis
```
