import "package:cisy_mobile/ui/dashboard/dashboard_view_model.dart";
import "package:cisy_mobile/ui/dashboard/widgets/dashboard_screen.dart";
import "package:go_router/go_router.dart";

import "../ui/auth/view_models/login_view_model.dart";
import "../ui/auth/view_models/signup_view_model.dart";
import "../ui/auth/widgets/auth_screen.dart";
import "../ui/calendar/calendar_view_model.dart";
import "../ui/calendar/widgets/calendar_screen.dart";
import "../ui/core/ui/app_shell.dart";
import "../ui/onboarding/onboarding_view_model.dart";
import "../ui/onboarding/widgets/onboarding_screen.dart";
import "../ui/profile/profile_view_model.dart";
import "../ui/profile/widgets/profile_screen.dart";
import "routes.dart";

GoRouter createRouter({
  required CalendarViewModel calendarViewModel,
  required ProfileViewModel profileViewModel,
}) {
  return GoRouter(
    initialLocation: Routes.onboarding,
    routes: [
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) =>
            OnboardingScreen(viewModel: OnboardingViewModel()),
      ),
      GoRoute(
        path: Routes.auth, // /auth oder /auth?tab=signup
        builder: (context, state) => AuthScreen(
          loginViewModel: LoginViewModel(),
          signupViewModel: SignupViewModel(),
          initialTab: state.uri.queryParameters["tab"] == "signup" ? 1 : 0,
        ),
      ),
      GoRoute(
        path: Routes.dashboard,
        builder: ((context, state) => DashboardScreen(
          viewModel: DashboardViewModel(
            lastPeriodStart: DateTime(2026,10,13),
            periodStartDates: [ // FIXME: from calendar -> backend
              DateTime(2026,10,16),
              DateTime(2026,11,19),
              DateTime(2026,12,13)
            ]
          ),
        )) 
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.calendar,
              builder: (context, state) =>
                  CalendarScreen(viewModel: calendarViewModel),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.profile,
              builder: (context, state) =>
                  ProfileScreen(viewModel: profileViewModel),
            ),
          ]),
        ],
      ),
    ],
  );
}