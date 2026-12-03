import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Isi nilai berikut menggunakan konfigurasi dari Firebase Console.
/// Jangan memasukkan service account atau private key ke aplikasi klien.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) throw UnsupportedError('Konfigurasi web belum disiapkan.');
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Platform ini belum dikonfigurasi.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'GANTI_DENGAN_FIREBASE_API_KEY',
    appId: 'GANTI_DENGAN_FIREBASE_APP_ID',
    messagingSenderId: 'GANTI_DENGAN_SENDER_ID',
    projectId: 'GANTI_DENGAN_PROJECT_ID',
  );
}
