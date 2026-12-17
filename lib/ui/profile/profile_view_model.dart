import "package:material_ui/material_ui.dart";

import "../../data/models/user_profile.dart";
import "../../data/repositories/auth_repository.dart";
import "../../data/repositories/profile_repository.dart";

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required this._repository,
    required this._authRepository,
  });

  final ProfileRepository _repository;
  final AuthRepository _authRepository;

  UserProfile? _profile;
  bool _isLoading = false;
  bool _isEditing = false;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isEditing => _isEditing;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    try {
      _profile = await _repository.getProfile();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void startEditing() {
    _isEditing = true;
    notifyListeners();
  }

  void cancelEditing() {
    _isEditing = false;
    notifyListeners();
  }

  Future<void> save(UserProfile updated) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _repository.updateProfile(updated);
      _profile = updated;
      _isEditing = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // The router redirects to onboarding once the user is logged out
  Future<void> logout() async {
    _isEditing = false;
    await _authRepository.logout();
  }

  static String? validateName(String? value) =>
      value == null || value.trim().isEmpty ? "Enter your name" : null;}
