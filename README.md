# KampusKu — Jadwal dan Tugas Kuliah

Aplikasi mobile Flutter untuk membantu mahasiswa mengatur jadwal kuliah, memantau tugas, melihat hari libur nasional, dan mengelola preferensi aplikasi.

## Anggota Kelompok

| No. | Nama | NIM |
|---:|---|---|
| 1 | Elfrina Maya | 240511300 |
| 2 | Eurecsan Dewantoro Putro | 24051130026 |
| 3 | Fulca Liya Furaidah | 24051130039 |

---

## 1. Fitur Aplikasi

- Registrasi, login, dan logout menggunakan **Firebase Authentication (Email/Password)**.
- Penyimpanan data profil pengguna ke **Cloud Firestore**.
- Pengelolaan jadwal kuliah: tambah, ubah, hapus, filter berdasarkan hari, deteksi bentrok, serta sinkronisasi SQLite–Firestore.
- Pengelolaan tugas kuliah: tambah, ubah, hapus, lihat detail, dan tandai selesai.
- Penyimpanan lokal jadwal dan tugas menggunakan **SQLite (`sqflite`)**.
- Penyimpanan preferensi pengingat menggunakan **SharedPreferences**.
- Ringkasan jadwal dan tenggat terdekat pada halaman Beranda.
- Informasi hari libur nasional Indonesia dari REST API **Nager.Date**.
- Navigasi utama melalui NavigationBar dan Drawer.
- State lintas halaman menggunakan Provider dan ChangeNotifier.

## 2. Teknologi

| Bagian | Teknologi |
|---|---|
| Bahasa dan UI | Dart, Flutter, Material 3 |
| State management | Provider, ChangeNotifier |
| Autentikasi | Firebase Authentication |
| Database cloud | Cloud Firestore |
| Database lokal | SQLite (`sqflite`) |
| Preferensi lokal | SharedPreferences |
| REST API | `http` — Nager.Date |
| Parsing JSON | `dart:convert`, `HolidayModel.fromJson` |

---

## 3. Persiapan Sebelum Menjalankan

Pastikan perangkat pengembangan sudah memiliki:

1. Flutter SDK dan Dart SDK.
2. Android Studio atau Android SDK beserta Android Emulator.
3. Visual Studio Code (opsional, sebagai editor).
4. Koneksi internet untuk mengambil dependency, autentikasi Firebase, sinkronisasi Firestore, dan data hari libur.

Periksa instalasi Flutter:

```bash
flutter doctor -v
```

Jalankan emulator Android terlebih dahulu, atau hubungkan perangkat Android dengan USB debugging aktif.

### Konfigurasi Firebase Android

Aplikasi pada source ini menggunakan konfigurasi Firebase berikut:

| Pengaturan | Nilai |
|---|---|
| Firebase Project ID | `aplikasi-firestore-fd559` |
| Android application ID | `com.example.kampusku` |
| File opsi Firebase aktif | `lib/firebase_options.dart` |
| Lokasi file konfigurasi Android | `android/app/google-services.json` |

File `google-services.json` tidak disertakan dalam repository/ZIP karena dikecualikan oleh `.gitignore`. Setiap komputer yang menjalankan aplikasi perlu memperoleh file konfigurasi Android dari Firebase Console.

Langkah konfigurasi:

1. Buka Firebase Console dan pilih project `aplikasi-firestore-fd559`.
2. Pada **Project settings → General → Your apps**, pilih aplikasi Android dengan package name `com.example.kampusku`.
3. Unduh `google-services.json`.
4. Letakkan file tersebut pada:

   ```text
   android/app/google-services.json
   ```

5. Pastikan file `lib/firebase_options.dart` dan `google-services.json` berasal dari Firebase project dan aplikasi Android yang sama. File yang digunakan oleh `main.dart` adalah `lib/firebase_options.dart` (bukan file duplikat di dalam folder `lib/config/`).
6. Di Firebase Console, aktifkan **Authentication → Sign-in method → Email/Password**.
7. Buat database **Cloud Firestore**.
8. Terapkan isi `firestore.rules` pada tab **Firestore Database → Rules**.

> Jangan mengganti konfigurasi dengan file dari project Firebase lain. Project ID dan package name harus sesuai. Jangan memasukkan Firebase Service Account JSON, private key, atau kredensial Admin SDK ke aplikasi.

---

## 4. Cara Menjalankan Aplikasi

Buka terminal pada folder utama project (folder yang berisi `pubspec.yaml`), kemudian jalankan:

```bash
flutter clean
flutter pub get
flutter run
```

Jika terdapat lebih dari satu perangkat terhubung, lihat daftar perangkat:

```bash
flutter devices
```

Kemudian pilih perangkat yang diinginkan:

```bash
flutter run -d <device_id>
```

Untuk memeriksa kode dan menjalankan pengujian:

```bash
flutter analyze
flutter test
```

**Catatan:** emulator/perangkat harus memiliki koneksi internet untuk login/registrasi Firebase, sinkronisasi Firestore, dan memuat data hari libur. Jadwal memiliki penyimpanan lokal dan antrean sinkronisasi ketika koneksi cloud belum tersedia.

---

## 5. Akun Uji

Source code tidak menyediakan akun demo bawaan atau kredensial pengguna yang dapat dipakai bersama. Buat akun uji melalui aplikasi:

1. Buka layar **Login**.
2. Tekan **Belum punya akun? Daftar**.
3. Isi nama, alamat email yang valid, kata sandi (minimal 6 karakter), dan konfirmasi kata sandi.
4. Tekan **Buat Akun**. Akun akan dibuat di Firebase Authentication dan data pengguna disimpan ke dokumen Firestore `users/{uid}`.
5. Setelah registrasi, masuk menggunakan email dan kata sandi tersebut. Logout tersedia pada layar **Profil → Keluar**.

---

## 6. Struktur Folder Utama

```text
lib/
├── app.dart
├── main.dart
├── firebase_options.dart
├── config/
│   └── app_config.dart
├── models/
│   ├── assignment_model.dart
│   ├── holiday_model.dart
│   ├── schedule_model.dart
│   └── user_model.dart
├── providers/
│   ├── assignment_provider.dart
│   ├── auth_provider.dart
│   ├── holiday_provider.dart
│   ├── schedule_provider.dart
│   └── settings_provider.dart
├── routes/
│   └── app_routes.dart
├── screens/
│   ├── assignments/
│   │   └── assignment_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── holidays/
│   │   └── holiday_screen.dart
│   ├── home/
│   │   └── home_screen.dart
│   ├── profile/
│   │   ├── profile_screen.dart
│   │   └── settings_screen.dart
│   └── schedules/
│       ├── schedule_form_screen.dart
│       └── schedule_screen.dart
├── services/
│   ├── auth_service.dart
│   ├── database_service.dart
│   ├── firestore_service.dart
│   ├── holiday_api_service.dart
│   ├── schedule_store.dart
│   └── schedule_sync_service.dart
├── utils/
│   ├── academic_activity.dart
│   ├── constants.dart
│   ├── date_helpers.dart
│   ├── schedule_helpers.dart
│   └── validators.dart
└── widgets/
    ├── empty_state_widget.dart
    ├── schedule_card.dart
    └── summary_card.dart
```

---

## 7. Pemetaan Modul ke File dan Layar Aplikasi

Pemetaan berikut menunjukkan lokasi implementasi yang dapat ditelusuri pada source code dan layar untuk demonstrasi.

| Modul | Implementasi pada source code | Layar/bukti aplikasi |
|---|---|---|
| **Job 1 — Pengenalan Flutter** | `lib/main.dart`, `lib/app.dart`, struktur folder `lib/`, `README.md` | Jalankan aplikasi pada emulator Android; tampilkan layar Login lalu Beranda. |
| **Job 2 — Dasar Dart** | `lib/models/`, `lib/providers/`, `lib/utils/academic_activity.dart`, `lib/utils/schedule_helpers.dart`, `lib/utils/date_helpers.dart`, `lib/utils/validators.dart` | Beranda (ringkasan aktivitas), Jadwal, dan Tugas. Contoh struktur data: `List<ScheduleModel>`, `List<AssignmentModel>`, dan `Map<String, dynamic>` pada model/layanan. |
| **Job 3 — OOP dan asynchronous Dart** | `lib/models/schedule_model.dart`, `assignment_model.dart`, `holiday_model.dart`, `user_model.dart`; `lib/services/`; `lib/providers/` | Jadwal, Form Jadwal, Tugas, Registrasi/Login, dan Hari Libur. Model menyediakan constructor serta `fromMap`/`toMap` atau `fromJson`; layanan memakai `Future`, `async/await`, dan penanganan error. |
| **Job 4 — Widget Flutter** | `lib/app.dart`, seluruh file pada `lib/screens/`, `lib/widgets/` | Login, Registrasi, Beranda, Jadwal, Tugas, Hari Libur, Profil, dan Pengaturan. `MaterialApp`, `Scaffold`, `AppBar`, `StatelessWidget`, `StatefulWidget`, `Text`, serta tombol digunakan pada layar aplikasi. |
| **Job 5 — Layout dasar** | `lib/screens/home/home_screen.dart`, `lib/screens/schedules/schedule_form_screen.dart`, `lib/screens/assignments/assignment_screen.dart`, `lib/widgets/summary_card.dart` | Beranda dan Form Jadwal/Tugas. Memakai `Row`, `Column`, `Container`, `Padding`, serta `Expanded`. |
| **Job 6 — Layout responsif dan reusable widget** | `lib/screens/`, `lib/widgets/summary_card.dart`, `schedule_card.dart`, `empty_state_widget.dart`, `lib/app.dart` | Daftar Jadwal, daftar Tugas, Hari Libur, dan halaman Login/Registrasi. Memakai `ListView`, custom widget berulang, `SafeArea`, dan `MediaQuery`. |
| **Job 7 — Form dan Validasi** | `lib/screens/auth/register_screen.dart`, `login_screen.dart`, `schedules/schedule_form_screen.dart`, `assignments/assignment_screen.dart`; `lib/utils/validators.dart` | Registrasi, Login, Tambah/Ubah Jadwal, Tambah/Ubah Tugas, Pengaturan. Ada `Form`, `GlobalKey`, `TextFormField`, `TextEditingController`, validator, dropdown, date picker, switch, `AlertDialog`, dan `SnackBar`. |
| **Job 8 — Navigasi multi-halaman** | `lib/app.dart`, `lib/routes/app_routes.dart`, `lib/screens/schedules/schedule_screen.dart`, `schedule_form_screen.dart` | NavigationBar dan Drawer untuk lima menu utama; named route untuk Login, Registrasi, Pengaturan, dan Form Jadwal. Form Jadwal menerima data melalui `arguments` dan mengembalikan `ScheduleModel` melalui `Navigator.pop`. |
| **Job 9 — State management** | `lib/app.dart`, `lib/providers/auth_provider.dart`, `schedule_provider.dart`, `assignment_provider.dart`, `holiday_provider.dart`, `settings_provider.dart` | Perubahan data yang terlihat pada Beranda, Jadwal, Tugas, Hari Libur, Profil, dan Pengaturan. `ChangeNotifierProvider`, `MultiProvider`, `Consumer`, `watch`, dan `read` digunakan untuk state lintas layar. |
| **Job 10 — Penyimpanan data lokal** | `lib/services/database_service.dart`, `lib/providers/settings_provider.dart`, `lib/screens/profile/settings_screen.dart` | Jadwal dan Tugas (SQLite); Pengaturan → Pengingat Tugas (SharedPreferences). Tabel SQLite meliputi `schedules`, `assignments`, dan `schedule_pending`. |
| **Job 11 — REST API dan JSON** | `lib/config/app_config.dart`, `lib/services/holiday_api_service.dart`, `lib/models/holiday_model.dart`, `lib/providers/holiday_provider.dart`, `lib/screens/holidays/holiday_screen.dart` | Hari Libur Nasional: pilih tahun, lihat daftar, tarik untuk refresh, dan lihat kondisi loading/error/kosong. |
| **Job 12 — Autentikasi dan Firebase** | `lib/firebase_options.dart`, `lib/services/auth_service.dart`, `firestore_service.dart`, `lib/providers/auth_provider.dart`, `firestore.rules` | Login, Registrasi, dan Profil → Keluar. Data akun disimpan pada Firebase Authentication dan dokumen profil `users/{uid}` pada Firestore. |

### Komponen reusable

| Widget | File | Digunakan pada |
|---|---|---|
| `SummaryCard` | `lib/widgets/summary_card.dart` | Beranda |
| `ScheduleCard` | `lib/widgets/schedule_card.dart` | Daftar Jadwal |
| `EmptyStateWidget` | `lib/widgets/empty_state_widget.dart` | Daftar Jadwal dan Tugas |

### Alur navigasi utama

```text
Login
 ├── Registrasi
 └── Beranda
      ├── Jadwal
      │    └── Tambah/Ubah Jadwal
      ├── Tugas
      │    └── Tambah/Ubah Tugas
      ├── Hari Libur Nasional
      └── Profil
           ├── Pengaturan
           └── Keluar → Login
```

---

## 8. REST API dan Konfigurasi

Aplikasi menggunakan Nager.Date Public Holidays untuk mengambil hari libur nasional Indonesia.

- Base URL: `https://date.nager.at/api/v3/PublicHolidays`
- Endpoint yang dipanggil: `/{tahun}/ID`
- File konfigurasi: `lib/config/app_config.dart`
- Implementasi request dan parsing: `lib/services/holiday_api_service.dart`
- Model JSON: `lib/models/holiday_model.dart`
- Batas waktu request: 15 detik (`AppConfig.requestTimeout`).

**API ini tidak memerlukan API key.** Karena itu tidak ada secret/API key yang perlu disimpan. Base URL dan timeout dipusatkan pada `lib/config/app_config.dart`. Koneksi menggunakan HTTPS.

Catatan pencocokan Job 11: implementasi saat ini menampilkan status loading, error, dan data kosong menggunakan Provider/Consumer (`HolidayProvider` dan `HolidayScreen`). Source code yang diperiksa **belum menggunakan widget `FutureBuilder`**. Jika penilaian mewajibkan `FutureBuilder` secara eksplisit, bagian layar Hari Libur perlu disesuaikan sebelum dinyatakan memenuhi seluruh poin Job 11.

---

## 9. Pengujian dan Bukti Presentasi

Perintah untuk memeriksa proyek:

```bash
flutter analyze
flutter test

---

## 10. Lisensi dan Catatan Pengembangan

Project ini dibuat untuk kebutuhan praktik mata kuliah Pengembangan Aplikasi Mobile. Periksa kembali konfigurasi Firebase, Firestore Rules, dependency, dan hasil pengujian pada perangkat masing-masing sebelum demonstrasi atau pengumpulan.

## 11. Daftar Sumber Luar dan Referensi

Sumber berikut digunakan sebagai referensi pengembangan dan layanan yang diakses aplikasi:

| Sumber | Kegunaan dalam aplikasi | Tautan |
|---|---|---|
| Flutter Documentation | Panduan framework, widget, layout, navigasi, dan proses build Flutter. | https://docs.flutter.dev/ |
| Dart Documentation | Referensi bahasa Dart, null safety, class, collection, dan asynchronous programming. | https://dart.dev/guides |
| Firebase Authentication for Flutter | Referensi autentikasi email/kata sandi. | https://firebase.google.com/docs/auth/flutter/start |
| Cloud Firestore for Flutter | Referensi penyimpanan dan pengambilan data profil pada Firestore. | https://firebase.google.com/docs/firestore/quickstart#flutter |
| Nager.Date Public Holidays API | Sumber data hari libur nasional yang diminta melalui REST API. | https://date.nager.at/Api |
| Provider (pub.dev) | Package state management berbasis Provider dan ChangeNotifier. | https://pub.dev/packages/provider |
| sqflite (pub.dev) | Package database SQLite lokal. | https://pub.dev/packages/sqflite |
| shared_preferences (pub.dev) | Package penyimpanan preferensi sederhana secara lokal. | https://pub.dev/packages/shared_preferences |
| http (pub.dev) | Package untuk melakukan HTTP request ke Nager.Date API. | https://pub.dev/packages/http |


Tautan sumber luar di atas merupakan dokumentasi dan layanan pihak ketiga. Detail implementasi yang digunakan tetap dapat ditelusuri pada `pubspec.yaml`, file konfigurasi, model, provider, dan service di folder `lib/`.

---
