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
2. Konfigurasi Firebase client sudah tersedia di `lib/firebase_options.dart` dan cocok dengan aplikasi Android pada `android/app/google-services.json`.
3. Buat project Firebase, aktifkan Authentication > Email/Password, dan buat Cloud Firestore jika backend Firebase belum disiapkan.
4. Terapkan aturan dari `firestore.rules` pada Firestore Rules jika backend Firebase digunakan.
5. Jalankan `flutter pub get`, lalu `flutter run`.

Tidak perlu mengubah file konfigurasi Firebase secara manual. `flutter pub get` memasang dependency; konfigurasi layanan Firebase dan setup backend sudah dipisahkan dari proses tersebut.

## Sumber API
Nager.Date Public Holidays: https://date.nager.at/api/v3/PublicHolidays/{year}/ID
