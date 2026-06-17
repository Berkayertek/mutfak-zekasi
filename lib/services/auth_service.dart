// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Kullanıcı durumunu dinleyen bir stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Kayıt Olma Fonksiyonu
  Future<String?> signUp({required String email, required String password}) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return "Success"; // Başarılı
    } on FirebaseAuthException catch (e) {
      return e.message; // Firebase'den gelen hatayı döndür
    }
  }

  // Giriş Yapma Fonksiyonu
  Future<String?> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return "Success";
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // Çıkış Yapma Fonksiyonu
  Future<void> signOut() async {
    await _auth.signOut();
  }
}