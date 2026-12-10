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
    apiKey: 'AIzaSyCTzROmjVBobG-s_KYxN4_1cHkoBErCTz0',
    appId: '1:754058349669:android:0cff0fba8df8e06a084a8c',
    messagingSenderId: '754058349669',
    projectId: 'aplikasi-firestore-fd559',
  );
}
