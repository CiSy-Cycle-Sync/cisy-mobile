import "package:material_ui/material_ui.dart";
import 'app.dart';
import "data/repositories/auth_repository.dart";
import "data/repositories/period_repository.dart";
import "data/repositories/profile_repository.dart";
import "data/services/api_client.dart";
import "ui/calendar/calendar_view_model.dart";

void main() {
  final apiClient = ApiClient();

  // TODO: load period days after login instead of on app start
  final calendarViewModel = CalendarViewModel(
    repository: PeriodRepository(api: apiClient),
    //FIXME: accountCreatedAt from backend
    accountCreatedAt: DateTime(2026, 12, 1),
  )..load();

  runApp(CisyApp(
    calendarViewModel: calendarViewModel,
    authRepository: AuthRepository(),
    profileRepository: ProfileRepository(),
  ));
}
