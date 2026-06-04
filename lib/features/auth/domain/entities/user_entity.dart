import 'package:equatable/equatable.dart';

/// Domain entity representing an authenticated user.
class UserEntity extends Equatable {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final DateTime createdAt;

  const UserEntity({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.createdAt,
  });

  /// Returns user's first name only.
  String get firstName => displayName.split(' ').first;

  @override
  List<Object?> get props => [uid, email, displayName, photoUrl, createdAt];
}
