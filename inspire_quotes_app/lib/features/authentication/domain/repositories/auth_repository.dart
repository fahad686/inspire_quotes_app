import 'package:firebase_auth/firebase_auth.dart' as fb;

abstract class AuthRepository {
  Stream<fb.User?> authStateChanges();
  Future<fb.User?> signInWithGoogle();
  Future<void> signOut();
}



