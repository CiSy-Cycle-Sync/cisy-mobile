import "../models/user_profile.dart";

class ProfileRepository {
  // TODO: replace mock with backend call
  Future<UserProfile> getProfile() async {
    return UserProfile(
      name: "Jane Doe",
      email: "janedoe@example.com",
      dateOfBirth: DateTime(1995, 5, 23),
      country: "Finland",
    );
  }

  // TODO: replace mock with backend call
  Future<void> updateProfile(UserProfile profile) async {}
}
