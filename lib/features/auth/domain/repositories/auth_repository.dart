import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gig_task_manager/core/errors/failures.dart';
import 'package:gig_task_manager/features/auth/domain/entities/user_entity.dart';

/// Abstract contract for authentication operations.
/// Implementations live in the data layer.
abstract class AuthRepository {
  /// Returns stream of current Firebase user (null when logged out).
  Stream<User?> get authStateChanges;

  /// Returns the currently signed-in user entity, or null.
  UserEntity? get currentUser;

  /// Sign in with email and password.
  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Register a new account with email, password and display name.
  Future<Either<Failure, UserEntity>> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  });

  /// Sign out the current user.
  Future<Either<Failure, Unit>> signOut();

  /// Update the user's display name.
  Future<Either<Failure, Unit>> updateDisplayName(String displayName);
}
