import 'package:firebase_auth/firebase_auth.dart';

import '../errors/app_exception.dart';

/// Maps Firebase exceptions to user-friendly [AppException] messages.
class FirebaseExceptionHandler {
  FirebaseExceptionHandler._();

  static AppException fromAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return const AuthException('No account found with this email.');
      case 'wrong-password':
        return const AuthException('Incorrect password. Please try again.');
      case 'email-already-in-use':
        return const AuthException('An account already exists with this email.');
      case 'invalid-email':
        return const AuthException('Please enter a valid email address.');
      case 'weak-password':
        return const AuthException('Password is too weak. Use at least 8 characters.');
      case 'user-disabled':
        return const AuthException('This account has been disabled.');
      case 'too-many-requests':
        return const AuthException('Too many attempts. Please try again later.');
      case 'invalid-credential':
        return const AuthException('Invalid email or password.');
      default:
        return AuthException(e.message ?? 'Authentication failed.', code: e.code);
    }
  }

  static String fromGeneric(Object error) {
    if (error is AppException) return error.message;
    if (error is FirebaseAuthException) return fromAuthException(error).message;
    return 'Something went wrong. Please try again.';
  }
}
