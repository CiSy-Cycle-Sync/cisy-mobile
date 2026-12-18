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
  String? _errorMessage;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isEditing => _isEditing;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _repository.getProfile();
    } catch (e) {
      _errorMessage = "Profile could not be loaded";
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
    _profile = null;
    await _authRepository.logout();
  }

  static String? validateName(String? value) =>
      value == null || value.trim().isEmpty ? "Enter your name" : null;}