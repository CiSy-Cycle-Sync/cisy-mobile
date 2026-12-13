import "../models/user_profile.dart";

class ProfileRepository {
  // TODO: replace mock with backend call
  Future<UserProfile> getProfile() async {
    return UserProfile(
      name: "Leia Organa",
      email: "leiaorgana@senat.alderaan",
      dateOfBirth: DateTime(1956, 10, 21),
      country: "Polis Massa",
    );
  }

  // TODO: replace mock with backend call
  Future<void> updateProfile(UserProfile profile) async {}
}
