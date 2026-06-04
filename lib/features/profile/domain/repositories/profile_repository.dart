import 'package:dartz/dartz.dart';
import 'package:gig_task_manager/core/errors/failures.dart';
import 'package:gig_task_manager/features/profile/domain/entities/profile_entity.dart';

/// Abstract contract for profile data operations.
abstract class ProfileRepository {
  /// Fetch the current user's profile by [uid].
  Future<Either<Failure, ProfileEntity>> getProfile(String uid);

  /// Update the user's display name.
  Future<Either<Failure, Unit>> updateDisplayName({
    required String uid,
    required String displayName,
  });

  /// Update the user's bio.
  Future<Either<Failure, Unit>> updateBio({
    required String uid,
    required String bio,
  });
}
