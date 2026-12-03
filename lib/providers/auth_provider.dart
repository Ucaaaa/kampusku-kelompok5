import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();
  User? get user => _service.currentUser;
  Stream<User?> get authChanges => _service.authChanges;
  bool loading = false;
  String? error;
  Future<bool> login(String email, String password) async { loading = true; error = null; notifyListeners(); try { await _service.login(email, password); return true; } on FirebaseAuthException catch (e) { error = _authMessage(e.code); return false; } catch (_) { error = 'Terjadi kesalahan. Silakan coba lagi.'; return false; } finally { loading = false; notifyListeners(); } }
  Future<bool> register(String name, String email, String password) async { loading = true; error = null; notifyListeners(); try { await _service.register(name, email, password); return true; } on FirebaseAuthException catch (e) { error = _authMessage(e.code); return false; } catch (_) { error = 'Registrasi gagal. Periksa koneksi dan konfigurasi Firebase.'; return false; } finally { loading = false; notifyListeners(); } }
  Future<void> logout() => _service.logout();
  Future<void> updateName(String uid, String name) => _service.updateName(uid, name);
  String _authMessage(String code) => switch (code) { 'email-already-in-use' => 'Email sudah terdaftar.', 'invalid-email' => 'Format email tidak valid.', 'weak-password' => 'Kata sandi terlalu lemah.', 'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Email atau kata sandi tidak sesuai.', 'network-request-failed' => 'Koneksi internet tidak tersedia.', _ => 'Terjadi kesalahan autentikasi. Silakan coba lagi.' };
}
