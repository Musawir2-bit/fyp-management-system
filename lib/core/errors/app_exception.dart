import 'package:equatable/equatable.dart';

/// Base application exception with user-friendly message.
class AppException extends Equatable implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];

  @override
  String toString() => message;
}

class AuthException extends AppException {
  const AuthException(super.message, {super.code});
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection. Please try again.']);
}

class FirestoreException extends AppException {
  const FirestoreException(super.message, {super.code});
}

class StorageException extends AppException {
  const StorageException(super.message, {super.code});
}
