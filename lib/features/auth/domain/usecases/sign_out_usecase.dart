import 'package:dartz/dartz.dart';
import 'package:gig_task_manager/core/errors/failures.dart';
import 'package:gig_task_manager/features/auth/domain/repositories/auth_repository.dart';

/// Use case for signing out the current user.
class SignOutUseCase {
  final AuthRepository _repository;

  SignOutUseCase(this._repository);

  Future<Either<Failure, Unit>> call() {
    return _repository.signOut();
  }
}
