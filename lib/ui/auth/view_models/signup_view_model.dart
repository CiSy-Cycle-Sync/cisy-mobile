import "package:material_ui/material_ui.dart";

import "../../../data/repositories/auth_repository.dart";
import "../../../data/repositories/profile_repository.dart";

class SignupViewModel extends ChangeNotifier {
  SignupViewModel({
    required this._authRepository,
    required this._profileRepository,
  });

  static const minPasswordLength = 8;

  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;

  bool _isLoading = false;
  bool _awaitingCode = false;
  String? _errorMessage;
  String? _infoMessage;
  String? _name;
  DateTime? _birthDate;
  String? _country;

  bool get isLoading => _isLoading;
  bool get awaitingCode => _awaitingCode;
  String? get errorMessage => _errorMessage;
  String? get infoMessage => _infoMessage;

  Future<void> signup({
    required String name,
    required DateTime birthDate,
    required String country,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _infoMessage = null;
    _name = name;
    _birthDate = birthDate;
    _country = country;
    notifyListeners();

    try {
      final done = await _authRepository.signup(
        email: email,
        password: password,
      );
      _awaitingCode = !done;
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = "Sign up failed. Please try again.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> verifyCode(String code) async {
    _isLoading = true;
    _errorMessage = null;
    _infoMessage = null;
    notifyListeners();

    try {
      await _authRepository.verifySignupCode(code);
      await _profileRepository.createProfile(
        name: _name!,
        dateOfBirth: _birthDate!,
        country: _country!,
      );
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = "Verification failed. Please try again.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resendCode() async {
    _errorMessage = null;
    _infoMessage = null;
    notifyListeners();

    try {
      await _authRepository.sendSignupCode();
      _infoMessage = "A new code has been sent";
    } catch (e) {
      _errorMessage = "Code could not be sent. Please try again.";
    }
    notifyListeners();
  }

  void editDetails() {
    _awaitingCode = false;
    _errorMessage = null;
    _infoMessage = null;
    notifyListeners();
  }

  static String? validateName(String? value) =>
      value == null || value.isEmpty ? "Enter your name" : null;

  static String? validateBirthDate(String? value) =>
      value == null || value.isEmpty ? "Select your birth date" : null;

  static String? validateCountry(String? value) =>
      value == null || value.isEmpty ? "Select your country" : null;

  static String? validatePassword(String? value) =>
      value == null || value.length < minPasswordLength
          ? "At least $minPasswordLength characters"
          : null;

  static String? validateCode(String? value) =>
      value == null || value.trim().length != 6 ? "Enter the 6-digit code" : null;
}