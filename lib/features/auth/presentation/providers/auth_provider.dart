import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gig_task_manager/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:gig_task_manager/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:gig_task_manager/features/auth/domain/entities/user_entity.dart';
import 'package:gig_task_manager/features/auth/domain/repositories/auth_repository.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/register_usecase.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:gig_task_manager/features/auth/domain/usecases/sign_out_usecase.dart';

// --- Infrastructure Providers ---

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

// --- Data Source Providers ---

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firestoreProvider),
  );
});

// --- Repository Providers ---

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
});

// --- Use Case Providers ---

final signInUseCaseProvider = Provider<SignInUseCase>((ref) {
  return SignInUseCase(ref.watch(authRepositoryProvider));
});

final registerUseCaseProvider = Provider<RegisterUseCase>((ref) {
  return RegisterUseCase(ref.watch(authRepositoryProvider));
});

final signOutUseCaseProvider = Provider<SignOutUseCase>((ref) {
  return SignOutUseCase(ref.watch(authRepositoryProvider));
});

// --- Auth State Stream Provider ---

/// Watches Firebase auth state changes. Emits User? (null = logged out).
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// Returns the current UserEntity if logged in, null otherwise.
final currentUserProvider = Provider<UserEntity?>((ref) {
  return ref.watch(authRepositoryProvider).currentUser;
});

// --- Auth Notifier ---

/// State notifier for auth actions (sign in, register, sign out).
class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  final SignInUseCase _signIn;
  final RegisterUseCase _register;
  final SignOutUseCase _signOut;

  AuthNotifier({
    required SignInUseCase signIn,
    required RegisterUseCase register,
    required SignOutUseCase signOut,
  })  : _signIn = signIn,
        _register = register,
        _signOut = signOut,
        super(const AsyncValue.data(null));

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    final result = await _signIn(email: email, password: password);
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

  Future<String?> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AsyncValue.loading();
    final result = await _register(
      email: email,
      password: password,
      displayName: displayName,
    );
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

  Future<String?> signOut() async {
    state = const AsyncValue.loading();
    final result = await _signOut();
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

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(
    signIn: ref.watch(signInUseCaseProvider),
    register: ref.watch(registerUseCaseProvider),
    signOut: ref.watch(signOutUseCaseProvider),
  );
});
