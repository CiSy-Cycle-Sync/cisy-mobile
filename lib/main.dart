import "package:clerk_flutter/clerk_flutter.dart";
import "package:material_ui/material_ui.dart";
import 'app.dart';
import "data/repositories/auth_repository.dart";
import "data/repositories/period_repository.dart";
import "data/repositories/profile_repository.dart";
import "data/services/api_client.dart";
import "ui/calendar/calendar_view_model.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final clerk = await ClerkAuthState.create(
    config: ClerkAuthConfig(
      publishableKey: const String.fromEnvironment("CLERK_PUBLISHABLE_KEY"),
    ),
  );

  final authRepository = AuthRepository(clerk: clerk);
  final apiClient = ApiClient(tokenProvider: authRepository.getToken);
  final periodRepository = PeriodRepository(api: apiClient);
  final profileRepository = ProfileRepository(
    api: apiClient,
    authRepository: authRepository,
  );

  final calendarViewModel = CalendarViewModel(
    repository: periodRepository,
    profileRepository: profileRepository,
  );

  void loadCalendarIfLoggedIn() {
    if (authRepository.isLoggedIn) calendarViewModel.load();
  }

  authRepository.addListener(loadCalendarIfLoggedIn);
  loadCalendarIfLoggedIn();

  runApp(CisyApp(
    calendarViewModel: calendarViewModel,
    periodRepository: periodRepository,
    authRepository: authRepository,
    profileRepository: profileRepository,
  ));
}