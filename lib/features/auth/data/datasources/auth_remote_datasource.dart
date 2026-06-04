import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gig_task_manager/core/errors/exceptions.dart';
import 'package:gig_task_manager/features/auth/data/models/user_model.dart';

/// Handles all Firebase Auth and Firestore user operations.
abstract class AuthRemoteDataSource {
  Stream<User?> get authStateChanges;
  User? get currentFirebaseUser;
  Future<UserModel> signInWithEmailAndPassword(String email, String password);
  Future<UserModel> registerWithEmailAndPassword(
      String email, String password, String displayName);
  Future<void> signOut();
  Future<void> updateDisplayName(String displayName);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRemoteDataSourceImpl({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  })  : _firebaseAuth = firebaseAuth,
        _firestore = firestore;

  @override
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  @override
  User? get currentFirebaseUser => _firebaseAuth.currentUser;

  @override
  Future<UserModel> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;
      return UserModel.fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e) {
      throw AuthException('An unexpected error occurred. Please try again.');
    }
  }

  @override
  Future<UserModel> registerWithEmailAndPassword(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;

      // Update display name in Firebase Auth
      await user.updateDisplayName(displayName);
      await user.reload();

      final updatedUser = _firebaseAuth.currentUser!;
      final userModel = UserModel.fromFirebaseUser(updatedUser).copyWith(
        displayName: displayName,
      );

      // Save user data to Firestore
      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(userModel.toFirestore());

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } catch (e) {
      throw AuthException('An unexpected error occurred. Please try again.');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw AuthException('Failed to sign out. Please try again.');
    }
  }

  @override
  Future<void> updateDisplayName(String displayName) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) throw AuthException('No authenticated user found.');

      await user.updateDisplayName(displayName);
      await _firestore.collection('users').doc(user.uid).update({
        'displayName': displayName,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw AuthException('Failed to update profile. Please try again.');
    }
  }

  /// Maps Firebase Auth error codes to domain exceptions.
  AuthException _mapFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'invalid-credential':
        return const AuthException('No account found with this email.');
      case 'wrong-password':
        return const AuthException('Incorrect password. Please try again.');
      case 'email-already-in-use':
        return const AuthException(
            'An account already exists with this email.');
      case 'weak-password':
        return const AuthException('Password must be at least 6 characters.');
      case 'invalid-email':
        return const AuthException('Please enter a valid email address.');
      case 'too-many-requests':
        return const AuthException(
            'Too many attempts. Please wait a moment and try again.');
      case 'network-request-failed':
        return const AuthException(
            'Network error. Please check your connection.');
      case 'user-disabled':
        return const AuthException('This account has been disabled.');
      default:
        return AuthException(e.message ?? 'Authentication failed.');
    }
  }
}
