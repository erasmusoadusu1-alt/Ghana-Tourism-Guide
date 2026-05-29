import 'package:firebase_auth/firebase_auth.dart';

abstract class FirebaseAuthDatasource {
  User? get currentUser;
  Stream<User?> get authStateChanges;

  Future<UserCredential> signUp(String email, String password);
  Future<void> updateDisplayName(String name);
  Future<UserCredential> signIn(String email, String password);
  
  Future<UserCredential?> signInWithGoogle();
  
  Future<void> verifyPhone(
    String phoneNumber, {
    required Function(String) onCodeSent,
    required Function(String) onError,
  });
  Future<UserCredential> signInWithPhoneNumber(String verificationId, String smsCode);
  
  Future<void> signOut();
  Future<void> resetPassword(String email);
}