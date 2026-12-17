import "package:material_ui/material_ui.dart";

import "../../../data/repositories/auth_repository.dart";

class SignupViewModel extends ChangeNotifier {
  SignupViewModel({required this._authRepository});

  static const minPasswordLength = 6;

  final AuthRepository _authRepository;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> signup({
    required String name,
    required DateTime birthDate,
    required String country,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // TODO: Clerk signup
      await _authRepository.login();
      return true;
    } catch (e) {
      _errorMessage = "Sign up failed. Please try again.";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  static String? validateName(String? value) =>
      value == null || value.isEmpty ? "Enter your name" : null;

  static String? validateBirthDate(String? value) =>
      value == null || value.isEmpty ? "Select your birth date" : null;

  static String? validateCountry(String? value) =>
      value == null || value.trim().isEmpty ? "Select your country" : null;

  static String? validatePassword(String? value) =>
      value == null || value.length < minPasswordLength
          ? "At least $minPasswordLength characters"
          : null;
}