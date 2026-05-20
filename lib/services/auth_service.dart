import 'package:firebase_auth/firebase_auth.dart';

import '../core/utils/firebase_exception_handler.dart';
import '../models/enums.dart';

/// Firebase Authentication wrapper.
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw FirebaseExceptionHandler.fromAuthException(e);
    }
  }

  Future<UserCredential> signUp({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw FirebaseExceptionHandler.fromAuthException(e);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw FirebaseExceptionHandler.fromAuthException(e);
    }
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      await currentUser?.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw FirebaseExceptionHandler.fromAuthException(e);
    }
  }

  Future<void> updateDisplayName(String name) async {
    await currentUser?.updateDisplayName(name);
  }
}

/// Sign-up payload including role selection.
class SignUpData {
  const SignUpData({
    required this.email,
    required this.password,
    required this.fullName,
    required this.role,
    this.department,
    this.phone,
  });

  final String email;
  final String password;
  final String fullName;
  final UserRole role;
  final String? department;
  final String? phone;
}
