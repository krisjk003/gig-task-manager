import 'package:equatable/equatable.dart';

/// Domain entity representing a user's editable profile data.
class ProfileEntity extends Equatable {
  final String uid;
  final String displayName;
  final String email;
  final String? photoUrl;
  final String? bio;
  final DateTime? updatedAt;

  const ProfileEntity({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    this.bio,
    this.updatedAt,
  });

  /// Returns user's first name only.
  String get firstName => displayName.split(' ').first;

  /// Returns initials (up to 2 characters) for avatar fallback.
  String get initials {
    final parts = displayName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return displayName.isNotEmpty ? displayName[0].toUpperCase() : '?';
  }

  ProfileEntity copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? photoUrl,
    String? bio,
    DateTime? updatedAt,
  }) {
    return ProfileEntity(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props =>
      [uid, displayName, email, photoUrl, bio, updatedAt];
}
