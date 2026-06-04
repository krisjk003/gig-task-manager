import 'package:dartz/dartz.dart';
import 'package:gig_task_manager/core/errors/exceptions.dart';
import 'package:gig_task_manager/core/errors/failures.dart';
import 'package:gig_task_manager/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:gig_task_manager/features/profile/domain/entities/profile_entity.dart';
import 'package:gig_task_manager/features/profile/domain/repositories/profile_repository.dart';

/// Concrete implementation of [ProfileRepository].
class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _remoteDataSource;

  ProfileRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, ProfileEntity>> getProfile(String uid) async {
    try {
      final profile = await _remoteDataSource.getProfile(uid);
      return Right(profile);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return const Left(ServerFailure('Failed to load profile.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateDisplayName({
    required String uid,
    required String displayName,
  }) async {
    try {
      await _remoteDataSource.updateDisplayName(
        uid: uid,
        displayName: displayName,
      );
      return const Right(unit);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return const Left(ServerFailure('Failed to update display name.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateBio({
    required String uid,
    required String bio,
  }) async {
    try {
      await _remoteDataSource.updateBio(uid: uid, bio: bio);
      return const Right(unit);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return const Left(ServerFailure('Failed to update bio.'));
    }
  }
}
