import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gig_task_manager/features/auth/presentation/providers/auth_provider.dart';
import 'package:gig_task_manager/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:gig_task_manager/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:gig_task_manager/features/profile/domain/entities/profile_entity.dart';
import 'package:gig_task_manager/features/profile/domain/repositories/profile_repository.dart';
import 'package:gig_task_manager/features/profile/domain/usecases/update_profile_usecase.dart';

// --- Data Source Providers ---

final profileRemoteDataSourceProvider =
    Provider<ProfileRemoteDataSource>((ref) {
  return ProfileRemoteDataSourceImpl(
    firestore: ref.watch(firestoreProvider),
    firebaseAuth: ref.watch(firebaseAuthProvider),
  );
});

// --- Repository Providers ---

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(ref.watch(profileRemoteDataSourceProvider));
});

// --- Use Case Providers ---

final getProfileUseCaseProvider = Provider<GetProfileUseCase>((ref) {
  return GetProfileUseCase(ref.watch(profileRepositoryProvider));
});

final updateDisplayNameUseCaseProvider =
    Provider<UpdateDisplayNameUseCase>((ref) {
  return UpdateDisplayNameUseCase(ref.watch(profileRepositoryProvider));
});

final updateBioUseCaseProvider = Provider<UpdateBioUseCase>((ref) {
  return UpdateBioUseCase(ref.watch(profileRepositoryProvider));
});

// --- Profile Data Provider ---

/// Fetches the current user's profile from Firestore.
/// Re-runs whenever the authenticated user changes.
final profileProvider = FutureProvider.autoDispose<ProfileEntity?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;

  final useCase = ref.watch(getProfileUseCaseProvider);
  final result = await useCase(user.uid);

  return result.fold(
    (failure) => null,
    (profile) => profile,
  );
});

// --- Profile Notifier ---

/// State notifier for profile update actions.
class ProfileNotifier extends StateNotifier<AsyncValue<void>> {
  final UpdateDisplayNameUseCase _updateDisplayName;
  final UpdateBioUseCase _updateBio;

  ProfileNotifier({
    required UpdateDisplayNameUseCase updateDisplayName,
    required UpdateBioUseCase updateBio,
  })  : _updateDisplayName = updateDisplayName,
        _updateBio = updateBio,
        super(const AsyncValue.data(null));

  /// Update user's display name.
  Future<String?> updateDisplayName({
    required String uid,
    required String displayName,
  }) async {
    state = const AsyncValue.loading();
    final result = await _updateDisplayName(uid: uid, displayName: displayName);
    return result.fold(
      (failure) {
        state = const AsyncValue.data(null);
        return failure.message;
      },
      (_) {
        state = const AsyncValue.data(null);
        return null;
      },
    );
  }

  /// Update user's bio.
  Future<String?> updateBio({
    required String uid,
    required String bio,
  }) async {
    state = const AsyncValue.loading();
    final result = await _updateBio(uid: uid, bio: bio);
    return result.fold(
      (failure) {
        state = const AsyncValue.data(null);
        return failure.message;
      },
      (_) {
        state = const AsyncValue.data(null);
        return null;
      },
    );
  }
}

final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, AsyncValue<void>>((ref) {
  return ProfileNotifier(
    updateDisplayName: ref.watch(updateDisplayNameUseCaseProvider),
    updateBio: ref.watch(updateBioUseCaseProvider),
  );
});
