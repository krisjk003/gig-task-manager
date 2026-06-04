/// Base exception class.
abstract class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

/// Firebase Authentication exceptions
class AuthException extends AppException {
  const AuthException(super.message);
}

/// Firestore exceptions
class DatabaseException extends AppException {
  const DatabaseException(super.message);
}

/// Network exceptions
class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// Validation exceptions
class ValidationException extends AppException {
  const ValidationException(super.message);
}
