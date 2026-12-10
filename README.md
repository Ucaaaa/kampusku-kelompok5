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

## Sinkronisasi Jadwal
- Jadwal disimpan ke SQLite lebih dulu, sehingga tetap bisa dipakai saat offline.
- Perubahan yang belum terkirim dicatat di tabel `schedule_pending`.
- Sinkronisasi mengirim antrean ke Firestore, lalu mengambil data terbaru dari server.
- Dijalankan saat aplikasi dimuat, setelah simpan/hapus, saat aplikasi dibuka kembali, dan saat daftar ditarik ke bawah.
- Uji logikanya dengan `flutter test`.

## Teknologi
Flutter/Dart, Provider, Firebase Authentication, Cloud Firestore, SQLite (sqflite), SharedPreferences, dan REST API Nager.Date.

## Menjalankan
1. Pasang Flutter stable dan Android SDK.
2. Lengkapi konfigurasi Firebase Android pada `lib/config/firebase_options.dart` menggunakan data aplikasi Android dari Firebase Console.
3. Buat project Firebase, aktifkan Authentication > Email/Password, dan buat Cloud Firestore.
4. Terapkan aturan dari `firestore.rules` pada Firestore Rules.
5. Jalankan `flutter pub get`, lalu `flutter run`.

## Sumber API
Nager.Date Public Holidays: https://date.nager.at/api/v3/PublicHolidays/{year}/ID

## Pemetaan modul 
| Modul | Implementasi | Layar |
|---|---|---|
| Job 1 | `lib/main.dart`, struktur `lib/`, README | Seluruh aplikasi |
| Job 2 | Model dan helper di `lib/models/`, `lib/utils/` | Jadwal, Tugas |
| Job 3 | `lib/models/`, `lib/services/` | Seluruh layar berbasis data |
| Job 4 | `lib/app.dart`, seluruh widget Flutter | Seluruh layar |
| Job 5 | `lib/screens/home/home_screen.dart`, `lib/widgets/summary_card.dart` | Beranda |
| Job 6 | `lib/app.dart`, `lib/screens/`, `lib/widgets/` | Daftar jadwal dan tugas |
| Job 7 | Menunggu lab sheet resmi | Belum dapat dipetakan |
| Job 8 | `lib/app.dart`, Drawer, NavigationBar, named route `scheduleForm` (kirim dan terima data) | Lima bagian utama, Form Jadwal |
| Job 9 | `lib/providers/` | Beranda, Jadwal, Tugas, Profil |
| Job 10 | `lib/services/database_service.dart`, `lib/providers/settings_provider.dart` | Jadwal, Tugas, Pengaturan |
| Job 11 | Menunggu lab sheet resmi | Belum dapat dipetakan |
| Job 12 | `lib/services/auth_service.dart`, `lib/services/firestore_service.dart`, `lib/config/firebase_options.dart` | Login, Registrasi, Profil |
| REST API | `lib/services/holiday_api_service.dart`, `lib/models/holiday_model.dart` | Hari Libur Nasional |