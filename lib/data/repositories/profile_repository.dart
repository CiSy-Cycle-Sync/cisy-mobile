import "../models/user_profile.dart";
import "../services/api_client.dart";
import "auth_repository.dart";

class ProfileRepository {
  ProfileRepository({
    required ApiClient api,
    required AuthRepository authRepository,
  })  : _api = api,
        _authRepository = authRepository;

  final ApiClient _api;
  final AuthRepository _authRepository;

  Future<UserProfile> getProfile() async {
    final json = await _api.get("/users/me") as Map<String, dynamic>;
    return UserProfile(
      name: json["fullname"] as String,
      email: _authRepository.email ?? "",
      dateOfBirth: DateTime.parse(json["birthdate"] as String),
      country: json["country"] as String,
      createdAt: DateTime.parse(json["created_at"] as String).toLocal(),
    );
  }

  Future<void> createProfile({
    required String name,
    required DateTime dateOfBirth,
    required String country,
  }) async {
    await _api.post("/users/me", {
      "fullname": name,
      "birthdate": _formatDate(dateOfBirth),
      "country": country,
    });
  }

  Future<void> updateProfile(UserProfile profile) async {
    await _api.put("/users/me", {
      "fullname": profile.name,
      "birthdate": _formatDate(profile.dateOfBirth),
      "country": profile.country,
    });
  }

  static String _formatDate(DateTime date) =>
      "${date.year.toString().padLeft(4, "0")}-"
      "${date.month.toString().padLeft(2, "0")}-"
      "${date.day.toString().padLeft(2, "0")}";
}