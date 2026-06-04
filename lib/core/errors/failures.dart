import 'package:equatable/equatable.dart';

/// Base failure class for clean architecture error handling.
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

/// Firebase Authentication failures
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Firestore / database failures
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

/// Network failures
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Validation failures
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Generic server failure
class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// User not found failure
class UserNotFoundFailure extends AuthFailure {
  const UserNotFoundFailure() : super('No account found with this email.');
}

/// Wrong password failure
class WrongPasswordFailure extends AuthFailure {
  const WrongPasswordFailure() : super('Incorrect password. Please try again.');
}

/// Email already in use failure
class EmailAlreadyInUseFailure extends AuthFailure {
  const EmailAlreadyInUseFailure()
      : super('An account already exists with this email.');
}

/// Weak password failure
class WeakPasswordFailure extends AuthFailure {
  const WeakPasswordFailure()
      : super('Password must be at least 6 characters.');
}

/// Invalid email failure
class InvalidEmailFailure extends AuthFailure {
  const InvalidEmailFailure() : super('Please enter a valid email address.');
}

/// Network error failure
class NetworkErrorFailure extends NetworkFailure {
  const NetworkErrorFailure()
      : super('Network error. Please check your connection.');
}
