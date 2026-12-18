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

  String? get email => _clerk.user?.email;

  Future<String?> getToken() async {
    if (!isLoggedIn) return null;
    final token = await _clerk.sessionToken();
    return token.jwt;
  }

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

    if (!_clerk.isSignedIn) {
      throw const AuthException("Email or password is incorrect");
    }
  }

  Future<void> logout() async {
    await _clerk.signOut();
  }

    Future<bool> signup({required String email, required String password}) async {
    try {
      await _clerk.attemptSignUp(
        strategy: clerk.Strategy.password,
        emailAddress: email,
        password: password,
        passwordConfirmation: password,
      );
    } on clerk.ClerkError catch (e) {
      throw AuthException(e.message);
    }

    if (_clerk.isSignedIn) return true;

    if (_clerk.signUp != null) {
      try {
        await sendSignupCode();
      } on clerk.ClerkError {
        return false;
      }
      return false;
    }

    throw const AuthException("Sign up failed. Please try again.");
  }

  Future<void> sendSignupCode() async {
    await _clerk.attemptSignUp(strategy: clerk.Strategy.emailCode);
  }

  Future<void> verifySignupCode(String code) async {
    try {
      await _clerk.attemptSignUp(
        strategy: clerk.Strategy.emailCode,
        code: code,
      );
    } on clerk.ClerkError {
      throw const AuthException("The code is incorrect");
    }

    if (!_clerk.isSignedIn) {
      throw const AuthException("The code is incorrect");
    }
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