import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gig_task_manager/core/errors/exceptions.dart';
import 'package:gig_task_manager/features/profile/data/models/profile_model.dart';

/// Handles all Firebase operations for user profile data.
abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile(String uid);
  Future<void> updateDisplayName(
      {required String uid, required String displayName});
  Future<void> updateBio({required String uid, required String bio});
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  ProfileRemoteDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseAuth firebaseAuth,
  })  : _firestore = firestore,
        _firebaseAuth = firebaseAuth;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return _firestore.collection('users').doc(uid);
  }

  @override
  Future<ProfileModel> getProfile(String uid) async {
    try {
      final doc = await _userDoc(uid).get();

      if (doc.exists) {
        return ProfileModel.fromFirestore(doc);
      }

      // Fallback: build from Firebase Auth user
      final authUser = _firebaseAuth.currentUser;
      if (authUser != null && authUser.uid == uid) {
        final model = ProfileModel.fromFirebaseUser(authUser);
        // Persist the profile document if it didn't exist
        await _userDoc(uid).set(model.toFirestore(), SetOptions(merge: true));
        return model;
      }

      throw const DatabaseException('Profile not found.');
    } on DatabaseException {
      rethrow;
    } catch (e) {
      throw DatabaseException('Failed to load profile: $e');
    }
  }

  @override
  Future<void> updateDisplayName({
    required String uid,
    required String displayName,
  }) async {
    try {
      // Update Firebase Auth display name
      final user = _firebaseAuth.currentUser;
      if (user != null && user.uid == uid) {
        await user.updateDisplayName(displayName);
      }

      // Update Firestore
      await _userDoc(uid).set(
        {
          'displayName': displayName,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      throw DatabaseException('Failed to update display name: $e');
    }
  }

  @override
  Future<void> updateBio({required String uid, required String bio}) async {
    try {
      await _userDoc(uid).set(
        {
          'bio': bio,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      throw DatabaseException('Failed to update bio: $e');
    }
  }
}
