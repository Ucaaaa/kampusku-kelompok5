# KampusKu — Jadwal dan Tugas Kuliah

Aplikasi Flutter untuk membantu mahasiswa mencatat jadwal kuliah, mengelola tugas, dan melihat hari libur nasional Indonesia.

## Fitur
- Registrasi, masuk, dan keluar menggunakan Firebase Authentication.
- Profil pengguna disimpan di Cloud Firestore.
- CRUD jadwal dan tugas dengan penyimpanan SQLite lokal serta upaya sinkronisasi ke Firestore.
- Ringkasan aktivitas pada Beranda.
- Informasi hari libur dari Nager.Date API.
- Preferensi pengingat disimpan menggunakan SharedPreferences.
- Navigasi lima bagian, Drawer, dan Provider/ChangeNotifier.

## Teknologi
Flutter/Dart, Provider, Firebase Authentication, Cloud Firestore, SQLite (sqflite), SharedPreferences, dan REST API Nager.Date.

## Menjalankan
1. Pasang Flutter stable dan Android SDK.
2. Lengkapi konfigurasi Firebase Android pada `lib/config/firebase_options.dart` menggunakan data aplikasi Android dari Firebase Console.
3. Buat project Firebase, aktifkan Authentication > Email/Password, dan buat Cloud Firestore.
4. Terapkan aturan dari `firestore.rules` pada Firestore Rules.
5. Jalankan `flutter pub get`, lalu `flutter run`.

Konfigurasi Firebase pada repositori ini masih berupa placeholder. Aplikasi belum dapat digunakan dengan Firebase sebelum nilai konfigurasi diganti dengan konfigurasi project milik kelompok. Jangan memasukkan service account/private key.

## Akun uji
Belum disediakan akun uji. Buat akun melalui menu Registrasi setelah konfigurasi Firebase selesai.

## Sumber API
Nager.Date Public Holidays: https://date.nager.at/api/v3/PublicHolidays/{year}/ID

## Pemetaan modul (berdasarkan instruksi proyek)
| Modul | Implementasi | Layar |
|---|---|---|
| Job 1 | `lib/main.dart`, struktur `lib/`, README | Seluruh aplikasi |
| Job 2 | Model dan helper di `lib/models/`, `lib/utils/` | Jadwal, Tugas |
| Job 3 | `lib/models/`, `lib/services/` | Seluruh layar berbasis data |
| Job 4 | `lib/app.dart`, seluruh widget Flutter | Seluruh layar |
| Job 5 | `lib/screens/home/home_screen.dart`, `lib/widgets/summary_card.dart` | Beranda |
| Job 6 | `lib/app.dart`, `lib/screens/`, `lib/widgets/` | Daftar jadwal dan tugas |
| Job 7 | Menunggu lab sheet resmi | Belum dapat dipetakan |
| Job 8 | `lib/app.dart`, navigasi Drawer dan NavigationBar | Lima bagian utama |
| Job 9 | `lib/providers/` | Beranda, Jadwal, Tugas, Profil |
| Job 10 | `lib/services/database_service.dart`, `lib/providers/settings_provider.dart` | Jadwal, Tugas, Pengaturan |
| Job 11 | Menunggu lab sheet resmi | Belum dapat dipetakan |
| Job 12 | `lib/services/auth_service.dart`, `lib/services/firestore_service.dart`, `lib/config/firebase_options.dart` | Login, Registrasi, Profil |
| REST API | `lib/services/holiday_api_service.dart`, `lib/models/holiday_model.dart` | Hari Libur Nasional |

## Catatan implementasi dan pengujian
- Kode dibuat sebagai fondasi proyek dan belum diuji dengan `flutter analyze`, emulator, atau build Android karena Flutter SDK tidak tersedia pada lingkungan pembuatan ZIP ini.
- Sinkronisasi Firestore pada operasi CRUD saat ini bersifat upaya kirim setelah penyimpanan lokal; kegagalan cloud ditangani agar data lokal tetap tersedia. Belum ada antrean sinkronisasi offline/retry otomatis atau penarikan data cloud ke SQLite.
- Job 7 dan Job 11 belum dapat dinyatakan terpenuhi sebelum lab sheet terkait tersedia.
- Ambil screenshot asli dari emulator dan simpan di folder `screenshots/` sebelum pengumpulan.
