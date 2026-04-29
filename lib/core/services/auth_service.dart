import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // 1. Mevcut kullanıcıyı anlık olarak dinlemek için (Giriş yapmış mı?)
  Stream<User?> get userStream => _auth.authStateChanges();

  // Mevcut kullanıcının bilgilerini tek seferlik almak için
  User? get currentUser => _auth.currentUser;

  // 2. Yeni Kayıt Olma (Register) - Kullanıcı adını da (displayName) kaydediyoruz!
  Future<String?> signUp(String email, String password, String username) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password,
      );
      
      // Kayıt başarılıysa, kullanıcı adını profile ekle
      await credential.user?.updateDisplayName(username);
      return null; // Null dönmesi "Hata yok, başarılı" demek
      
    } on FirebaseAuthException catch (e) {
      return e.message; // Hata varsa mesajı döndür (Örn: Şifre çok kısa)
    }
  }

  // 3. Giriş Yapma (Login)
  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // Başarılı
    } on FirebaseAuthException catch (e) {
      return e.message; // Hatalı şifre vb.
    }
  }

  // 4. Çıkış Yapma (Logout)
  Future<void> signOut() async {
    await _auth.signOut();
  }
}