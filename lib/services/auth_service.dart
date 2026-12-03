import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  User? get currentUser => _auth.currentUser;
  Stream<User?> get authChanges => _auth.authStateChanges();
  Future<void> register(String name, String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    await credential.user!.updateDisplayName(name.trim());
    await _db.collection('users').doc(credential.user!.uid).set({'uid': credential.user!.uid, 'name': name.trim(), 'email': email.trim(), 'createdAt': FieldValue.serverTimestamp()});
  }
  Future<void> login(String email, String password) async => _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  Future<void> logout() => _auth.signOut();
  Future<void> updateName(String uid, String name) async {
    await _db.collection('users').doc(uid).set({'name': name}, SetOptions(merge: true));
    await _auth.currentUser?.updateDisplayName(name);
  }
}
