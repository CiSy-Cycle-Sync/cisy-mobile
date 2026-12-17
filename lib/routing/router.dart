import "package:cisy_mobile/ui/dashboard/dashboard_view_model.dart";
import "package:cisy_mobile/ui/dashboard/widgets/dashboard_screen.dart";
import "package:cisy_mobile/ui/profile/change_password_view_model.dart";
import "package:cisy_mobile/ui/profile/widgets/change_password_screen.dart";
import "package:go_router/go_router.dart";

import "../data/repositories/auth_repository.dart";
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

// Routes that can be opened without being logged in
const _publicRoutes = {Routes.onboarding, Routes.auth};

GoRouter createRouter({
  required AuthRepository authRepository,
  required CalendarViewModel calendarViewModel,
  required ProfileViewModel profileViewModel,
}) {
  return GoRouter(
    initialLocation: Routes.calendar,
    refreshListenable: authRepository,
    redirect: (context, state) {
      final isPublic = _publicRoutes.contains(state.matchedLocation);

      if (!authRepository.isLoggedIn && !isPublic) return Routes.onboarding;
      if (authRepository.isLoggedIn && isPublic) return Routes.calendar;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) =>
            OnboardingScreen(viewModel: OnboardingViewModel()),
      ),
      GoRoute(
        path: Routes.auth, // /auth oder /auth?tab=signup
        builder: (context, state) => AuthScreen(
          loginViewModel: LoginViewModel(authRepository: authRepository),
          signupViewModel: SignupViewModel(authRepository: authRepository),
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
      GoRoute(
        path: Routes.profile,
        builder: (context, state) => ProfileScreen(viewModel: profileViewModel),
        routes: [
          GoRoute(
            path: "change-password",
            builder: (context, state) => ChangePasswordScreen(
              viewModel: ChangePasswordViewModel(authRepository: authRepository),
            ),
          ),
        ],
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