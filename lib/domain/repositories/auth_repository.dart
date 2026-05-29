import 'package:firebase_auth/firebase_auth.dart';
import '../entities/user_profile.dart';

abstract class AuthRepository {
  // Added these two missing getters!
  User? get currentUser;
  Stream<User?> get authStateChanges;
  
  Future<UserProfile?> signIn(String email, String password);
  Future<UserProfile?> signUp(String email, String password, String name);
  Future<void> signOut();
  Future<void> resetPassword(String email);

  Future<UserProfile?> signInWithGoogle();
  
  Future<void> verifyPhone(
    String phoneNumber, {
    required Function(String) onCodeSent,
    required Function(String) onError,
  });

  Future<UserProfile?> signInWithPhoneNumber(String verificationId, String smsCode);
}