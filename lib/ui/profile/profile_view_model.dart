import "package:material_ui/material_ui.dart";

import "../../data/models/user_profile.dart";
import "../../data/repositories/profile_repository.dart";

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({required this._repository});

  final ProfileRepository _repository;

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

  static String? validateName(String? value) =>
      value == null || value.trim().isEmpty ? "Enter your name" : null;

  // Basic format check only, the real verification happens via Clerk
  static final _emailPattern = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$");

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return "Enter your email";
    if (!_emailPattern.hasMatch(value.trim())) return "Enter a valid email";
    return null;
  }
}
