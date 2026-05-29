import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../domain/entities/user_profile.dart'; // Make sure this path is correct for your setup
import '../domain/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;

  firebase_auth.User? _currentUser;
  UserProfile? _userProfile;
  bool _isLoading = false;
  String? _error;

  // The constructor takes your Clean Architecture repository
  AuthProvider(this._authRepository) {
    _authRepository.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  // --- GETTERS (What your UI screens look for) ---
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

  // --- GOOGLE AUTH ---
  Future<void> signInWithGoogle() async {
    _setLoading(true);
    try {
      _userProfile = await _authRepository.signInWithGoogle();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // --- PHONE AUTH ---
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

  // A handy helper to manage the loading spinner state
  void _setLoading(bool value) {
    _isLoading = value;
    if (value) _error = null;
    notifyListeners();
  }
}