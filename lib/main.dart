import "package:material_ui/material_ui.dart";
import 'app.dart';
import "data/repositories/auth_repository.dart";
import "data/repositories/profile_repository.dart";
import "ui/calendar/calendar_view_model.dart";

void main() {
  final calendarViewModel = CalendarViewModel(
    //FIXME: accountCreatedAt from backend
    accountCreatedAt: DateTime(2026,12,1)
    );

    runApp(CisyApp(
      calendarViewModel: calendarViewModel,
      authRepository: AuthRepository(),
      profileRepository: ProfileRepository(),
    ));
}
