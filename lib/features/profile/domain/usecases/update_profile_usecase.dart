import 'package:dartz/dartz.dart';
import 'package:gig_task_manager/core/errors/failures.dart';
import 'package:gig_task_manager/features/profile/domain/entities/profile_entity.dart';
import 'package:gig_task_manager/features/profile/domain/repositories/profile_repository.dart';

/// Use case for fetching the user's profile.
class GetProfileUseCase {
  final ProfileRepository _repository;

  GetProfileUseCase(this._repository);

  Future<Either<Failure, ProfileEntity>> call(String uid) {
    return _repository.getProfile(uid);
  }
}

/// Use case for updating the user's display name.
class UpdateDisplayNameUseCase {
  final ProfileRepository _repository;

  UpdateDisplayNameUseCase(this._repository);

  Future<Either<Failure, Unit>> call({
    required String uid,
    required String displayName,
  }) {
    return _repository.updateDisplayName(
      uid: uid,
      displayName: displayName.trim(),
    );
  }
}

/// Use case for updating the user's bio.
class UpdateBioUseCase {
  final ProfileRepository _repository;

  UpdateBioUseCase(this._repository);

  Future<Either<Failure, Unit>> call({
    required String uid,
    required String bio,
  }) {
    return _repository.updateBio(uid: uid, bio: bio.trim());
  }
}
