import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

import "routing/router.dart";
import "ui/calendar/calendar_view_model.dart";
import "ui/onboarding/widgets/onboarding_screen.dart";
import "ui/onboarding/onboarding_view_model.dart";
import "ui/calendar/widgets/calendar_screen.dart";
import "ui/core/themes/app_theme.dart";

class CisyApp extends StatefulWidget {
  const CisyApp({super.key, required this.calendarViewModel});

  final CalendarViewModel calendarViewModel;

  @override
  State<CisyApp> createState() => _CisyAppState();
}

class _CisyAppState extends State<CisyApp> {
  late final GoRouter _router = 
      createRouter(calendarViewModel: widget.calendarViewModel);

  @override
  void dispose() {
    _router.dispose();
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
    );
  }
}
