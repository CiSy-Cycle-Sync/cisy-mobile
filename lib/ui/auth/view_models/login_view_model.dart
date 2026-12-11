import "package:material_ui/material_ui.dart";

class LoginViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> login({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // TODO: Clerk login
      return true;
    } catch (e) {
      _errorMessage = "Login failed. Please try again.";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  static String? validateEmail(String? value) =>
      value == null || value.isEmpty ? "Enter your email" : null;

  static String? validatePassword(String? value) =>
      value == null || value.isEmpty ? "Enter your password" : null;
}