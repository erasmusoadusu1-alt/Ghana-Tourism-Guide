import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;

  firebase_auth.User? _currentUser;
  UserProfile? _userProfile;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._authRepository) {
    _authRepository.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  firebase_auth.User? get currentUser => _currentUser;
  UserProfile? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  String? get error => _error;

  // --- EMAIL AUTH ---
  Future<void> signUp(String email, String password, String name) async {
    _setLoading(true);
    try {
      _userProfile = await _authRepository.signUp(email, password, name);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signIn(String email, String password) async {
    _setLoading(true);
    try {
      _userProfile = await _authRepository.signIn(email, password);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // --- GOOGLE AUTH (New) ---
  Future<void> signInWithGoogle() async {
    _setLoading(true);
    try {
      // This calls the repository method (Make sure it's in your AuthRepository!)
      _userProfile = await _authRepository.signInWithGoogle();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // --- PHONE AUTH (New) ---
  Future<void> verifyPhone(
    String phoneNumber, {
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    _setLoading(true);
    try {
      await _authRepository.verifyPhone(
        phoneNumber,
        onCodeSent: onCodeSent,
        onError: onError,
      );
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signInWithPhoneNumber(String verificationId, String smsCode) async {
    _setLoading(true);
    try {
      _userProfile = await _authRepository.signInWithPhoneNumber(verificationId, smsCode);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // --- UTILS ---
  Future<void> signOut() async {
    try {
      await _authRepository.signOut();
      _userProfile = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _authRepository.resetPassword(email);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) _error = null;
    notifyListeners();
  }
}