import "package:clerk_auth/clerk_auth.dart" as clerk;
import "package:clerk_flutter/clerk_flutter.dart";
import "package:material_ui/material_ui.dart";

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;
}

class AuthRepository extends ChangeNotifier {
  AuthRepository({required this._clerk}) {
    _clerk.addListener(notifyListeners);
  }

  final ClerkAuthState _clerk;

  bool get isLoggedIn => _clerk.isSignedIn;

  String? get userId => _clerk.user?.id;

  Future<void> login({required String email, required String password}) async {
    try {
      await _clerk.attemptSignIn(
        strategy: clerk.Strategy.password,
        identifier: email,
        password: password,
      );
    } on clerk.ClerkError catch (e) {
      debugPrint("CLERK ERROR: $e");
      throw const AuthException("Email or password is incorrect");
    }

    debugPrint("SIGNED IN: ${_clerk.isSignedIn}");
    debugPrint("SIGN IN STATE: ${_clerk.signIn}");

    if (!_clerk.isSignedIn) {
      throw const AuthException("Email or password is incorrect");
    }
  }

  Future<void> logout() async {
    await _clerk.signOut();
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _clerk.updateUserPassword(
        currentPassword,
        newPassword,
        signOut: false,
      );
    } on clerk.ClerkError{
      throw const AuthException("Current password is incorrect");
    }
  }

  @override
  void dispose() {
    _clerk.removeListener(notifyListeners);
    super.dispose();
  }
}