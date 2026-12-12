import "package:cisy_mobile/ui/auth/view_models/login_view_model.dart";
import "package:cisy_mobile/ui/auth/view_models/signup_view_model.dart";
import "package:cisy_mobile/ui/auth/widgets/auth_screen.dart";
import "package:cisy_mobile/ui/core/themes/app_theme.dart";
import "package:material_ui/material_ui.dart";
import "ui/calendar/calendar_view_model.dart";
import "ui/onboarding/widgets/onboarding_screen.dart";
import "ui/onboarding/onboarding_view_model.dart";
import "ui/calendar/widgets/calendar_screen.dart";

class CisyApp extends StatelessWidget {
  const CisyApp({super.key, required this.calendarViewModel});

  final CalendarViewModel calendarViewModel;
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CiSy',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const NoStretchScroll(),
      theme: AppTheme.light,
      home: OnboardingScreen(viewModel: OnboardingViewModel()) 
      //AuthScreen(loginViewModel: LoginViewModel(), signupViewModel: SignupViewModel()) 
      //CalendarScreen(viewModel: calendarViewModel)
    );
  }
}
