import "package:material_ui/material_ui.dart";

class AuthRepository extends ChangeNotifier {
  // TODO: mock, always logged in on app start; replace with Clerk session
  bool _isLoggedIn = true;

  bool get isLoggedIn => _isLoggedIn;

  // TODO: replace mock with Clerk login
  Future<void> login() async {
    _isLoggedIn = true;
    notifyListeners();
  }

  // TODO: replace mock with Clerk logout
  Future<void> logout() async {
    _isLoggedIn = false;
    notifyListeners();
  }

  Future<void> changePassword(
    {
      required String currentPassword,
      required String newPassword
    }
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
