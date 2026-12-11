import "package:material_ui/material_ui.dart";

import "../view_models/login_view_model.dart";
import "../view_models/signup_view_model.dart";
import "login_form.dart";
import "signup_form.dart";

class AuthScreen extends StatelessWidget {
  const AuthScreen({
    super.key,
    required this.loginViewModel,
    required this.signupViewModel,
    this.initialTab = 0,
  });

  final LoginViewModel loginViewModel;
  final SignupViewModel signupViewModel;
  final int initialTab; // 0 = login, 1 = signup

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
                child: TabBar(
                  labelColor: Colors.black,
                  unselectedLabelColor: Colors.grey.shade300,
                  labelStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                  indicator: const UnderlineTabIndicator(
                    borderSide: BorderSide(color: Colors.black, width: 1.5),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  overlayColor: WidgetStateProperty.all(Colors.transparent),
                  tabs: const [
                    Tab(text: "Log in"),
                    Tab(text: "Sign up"),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    LoginForm(viewModel: loginViewModel),
                    SignupForm(viewModel: signupViewModel),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}