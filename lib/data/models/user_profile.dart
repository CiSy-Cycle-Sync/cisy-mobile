import "package:material_ui/material_ui.dart";

@immutable
class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.dateOfBirth,
    required this.country,
    required this.createdAt,
  });

  final String name;
  final String email;
  final DateTime dateOfBirth;
  final String country;
  final DateTime createdAt;

  UserProfile copyWith({
    String? name,
    DateTime? dateOfBirth,
    String? country,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      country: country ?? this.country,
      createdAt: createdAt
    );
  }
}
