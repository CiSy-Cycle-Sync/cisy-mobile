import "package:material_ui/material_ui.dart";

import "../../data/repositories/auth_repository.dart";

class ChangePasswordViewModel extends ChangeNotifier {
  ChangePasswordViewModel({required this._authRepository});

  static const minPasswordLength = 6;

  final AuthRepository _authRepository;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (currentPassword == newPassword) {
      _errorMessage = "New password must be different from the current one";
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = "Password could not be changed. Please try again.";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  static String? validateCurrentPassword(String? value) =>
      value == null || value.isEmpty ? "Enter your current password" : null;

  static String? validateNewPassword(String? value) =>
      value == null || value.length < minPasswordLength
          ? "At least $minPasswordLength characters"
          : null;
}