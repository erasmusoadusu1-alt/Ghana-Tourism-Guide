import 'package:firebase_auth/firebase_auth.dart';
import 'package:tourism_guid/domain/entities/user_profile.dart';
import 'package:tourism_guid/domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';
import '../datasources/firebase_user_datasource.dart';
import '../models/user_profile_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDatasource _authDatasource;
  final FirebaseUserDatasource _userDatasource;

  AuthRepositoryImpl(
    this._authDatasource,
    this._userDatasource,
  );

  @override
  Stream<User?> get authStateChanges => _authDatasource.authStateChanges;

  @override
  User? get currentUser => _authDatasource.currentUser;

  @override
  Future<UserProfile> signUp(String email, String password, String name) async {
    try {
      final userCredential = await _authDatasource.signUp(email, password);
      final user = userCredential.user;

      if (user == null) {
        throw Exception('User creation failed');
      }

      await _authDatasource.updateDisplayName(name);

      final userProfile = UserProfileModel(
        id: user.uid,
        email: email,
        name: name,
        createdAt: DateTime.now(),
      );

      await _userDatasource.createUserProfile(userProfile);

      return userProfile;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserProfile> signIn(String email, String password) async {
    try {
      final userCredential = await _authDatasource.signIn(email, password);
      final user = userCredential.user;

      if (user == null) {
        throw Exception('User sign in failed');
      }

      var userProfile = await _userDatasource.getUserProfile(user.uid);

      // --- FIXED: AUTO-CREATE FOR EMAIL LOGIN ---
      // If the user exists in Auth but has no database document, create one!
      if (userProfile == null) {
        userProfile = UserProfileModel(
          id: user.uid,
          email: user.email ?? email,
          name: user.displayName ?? 'Ghana Explorer', 
          createdAt: DateTime.now(),
        );
        await _userDatasource.createUserProfile(userProfile);
      }

      return userProfile;
    } catch (e) {
      rethrow;
    }
  }

  // --- GOOGLE SIGN IN ---
  @override
  Future<UserProfile?> signInWithGoogle() async {
    try {
      final userCredential = await _authDatasource.signInWithGoogle();
      final user = userCredential?.user;
      
      if (user == null) return null; // User cancelled the login

      var userProfile = await _userDatasource.getUserProfile(user.uid);

      if (userProfile == null) {
        userProfile = UserProfileModel(
          id: user.uid,
          email: user.email ?? '',
          name: user.displayName ?? 'Ghana Explorer',
          createdAt: DateTime.now(),
        );
        await _userDatasource.createUserProfile(userProfile);
      }

      return userProfile;
    } catch (e) {
      rethrow;
    }
  }

  // --- PHONE AUTHENTICATION ---
  @override
  Future<void> verifyPhone(
    String phoneNumber, {
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    try {
      await _authDatasource.verifyPhone(
        phoneNumber,
        onCodeSent: onCodeSent,
        onError: onError,
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserProfile?> signInWithPhoneNumber(String verificationId, String smsCode) async {
    try {
      final userCredential = await _authDatasource.signInWithPhoneNumber(verificationId, smsCode);
      final user = userCredential.user;

      if (user == null) {
        throw Exception('Phone sign in failed');
      }

      var userProfile = await _userDatasource.getUserProfile(user.uid);

      if (userProfile == null) {
        userProfile = UserProfileModel(
          id: user.uid,
          email: '', 
          name: 'Mobile User',
          createdAt: DateTime.now(),
        );
        await _userDatasource.createUserProfile(userProfile);
      }

      return userProfile;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    await _authDatasource.signOut();
  }

  @override
  Future<void> resetPassword(String email) async {
    await _authDatasource.resetPassword(email);
  }
}