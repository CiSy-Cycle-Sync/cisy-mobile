import "package:cisy_mobile/ui/core/reusable_components/app_text_field.dart";
import "package:cisy_mobile/ui/core/reusable_components/continue_btn.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

import "../../../routing/routes.dart";
import "../view_models/login_view_model.dart";

const _linkColor = Color(0xFF5B7FD6);

class LoginForm extends StatefulWidget {
  const LoginForm({super.key, required this.viewModel});

  final LoginViewModel viewModel;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm>
    with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  bool get wantKeepAlive => true; // sekme değişince yazılanlar silinmesin

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await widget.viewModel.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  
    if (success && context.mounted) {
      context.go(Routes.calendar);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final viewModel = widget.viewModel;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: "Your Email",
                  hint: "Enter your email",
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: LoginViewModel.validateEmail,
                ),
                const SizedBox(height: 20),
                AppTextField(
                  label: "Password",
                  hint: "Enter your password",
                  controller: _passwordController,
                  isPassword: true,
                  validator: LoginViewModel.validatePassword,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      // TODO: forgot password
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: _linkColor,
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text("Forgot password?"),
                  ),
                ),
                if (viewModel.errorMessage != null) ...[
                  Text(
                    viewModel.errorMessage!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 8),
                ContinueButton(
                  label: "Continue",
                  isLoading: viewModel.isLoading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    GestureDetector(
                      onTap: () => DefaultTabController.of(context).animateTo(1),
                      child: const Text(
                        "Sign up",
                        style: TextStyle(color: _linkColor),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}