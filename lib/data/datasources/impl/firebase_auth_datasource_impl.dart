import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../firebase_auth_datasource.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class FirebaseAuthDatasourceImpl implements FirebaseAuthDatasource {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  @override
  Future<UserCredential> signUp(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> updateDisplayName(String name) async {
    await _auth.currentUser?.updateDisplayName(name);
  }

  @override
  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // --- GOOGLE SIGN IN LOGIC (Updated for 6.2.1 Stability) ---
  @override
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // We pass the Web Client ID explicitly if the app is running on the web
      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: kIsWeb 
            ? '587845056458-rngfl6i22f637lurg64fu0atfu69limh.apps.googleusercontent.com' 
            : null,
      );
      
      // 1. Trigger the Google pop-up
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      // 2. NULL CHECK: Safely check if the user canceled the sign-in
      if (googleUser == null) {
        // If they just closed the popup manually, we throw a specific error
        throw Exception("Sign-in canceled by user."); 
      }
      
      // 3. Since we checked for null above, Dart knows this is 100% safe to call
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      // 4. Create the Firebase credential directly from googleAuth
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 5. Sign in to Firebase and return the data
      return await _auth.signInWithCredential(credential);
      
    } catch (e) {
      // --- THE SILENT KILLER IS DEAD ---
      // This forces the app to bubble the exact error up to the UI!
      throw Exception(e.toString());
    }
  }

  // --- PHONE AUTH LOGIC ---
  @override
  Future<void> verifyPhone(
    String phoneNumber, {
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (FirebaseAuthException e) => onError(e.message ?? "Failed"),
      codeSent: (String vId, int? token) => onCodeSent(vId),
      codeAutoRetrievalTimeout: (String vId) {},
    );
  }

  @override
  Future<UserCredential> signInWithPhoneNumber(String verificationId, String smsCode) async {
    AuthCredential credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return await _auth.signInWithCredential(credential);
  }

  @override
  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }

  @override
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}