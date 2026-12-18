import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

import "data/repositories/auth_repository.dart";
import "data/repositories/period_repository.dart";
import "data/repositories/profile_repository.dart";
import "routing/router.dart";
import "ui/calendar/calendar_view_model.dart";
import "ui/core/themes/app_theme.dart";
import "ui/profile/profile_view_model.dart";

class CisyApp extends StatefulWidget {
  const CisyApp({
    super.key,
    required this.calendarViewModel,
    required this.periodRepository,
    required this.authRepository,
    required this.profileRepository,
  });

  final CalendarViewModel calendarViewModel;
  final PeriodRepository periodRepository;
  final AuthRepository authRepository;
  final ProfileRepository profileRepository;

  @override
  State<CisyApp> createState() => _CisyAppState();
}

class _CisyAppState extends State<CisyApp> {
  // TODO: load profile after login instead of on app start
  late final ProfileViewModel _profileViewModel =
      ProfileViewModel(
        repository: widget.profileRepository,
        authRepository: widget.authRepository,
      );

  late final GoRouter _router = createRouter(
    authRepository: widget.authRepository,
    calendarViewModel: widget.calendarViewModel,
    periodRepository: widget.periodRepository,
    profileRepository: widget.profileRepository,
    profileViewModel: _profileViewModel,
  );

  @override
  void dispose() {
    _router.dispose();
    _profileViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'CiSy',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const NoStretchScroll(),
      theme: AppTheme.light,
      routerConfig: _router,
      builder: (context, child) {
        // ignore: deprecated_member_use
        return MaterialUiCompatibilityBridge(child: child!);
      },
    );
  }
}
