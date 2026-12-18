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

  final apiClient = ApiClient();
  final periodRepository = PeriodRepository(api: apiClient);

  // TODO: load period days after login 
  final calendarViewModel = CalendarViewModel(
    repository: periodRepository,
    //FIXME: accountCreatedAt from backend
    accountCreatedAt: DateTime(2026, 12, 1),
  )..load();

  runApp(CisyApp(
    calendarViewModel: calendarViewModel,
    periodRepository: periodRepository,
    authRepository: AuthRepository(clerk: clerk),
    profileRepository: ProfileRepository(),
  ));
}