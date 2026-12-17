import "package:cisy_mobile/ui/core/reusable_components/app_country_field.dart";
import "package:cisy_mobile/ui/core/reusable_components/app_date_field.dart";
import "package:cisy_mobile/ui/core/reusable_components/app_email_field.dart";
import "package:cisy_mobile/ui/core/reusable_components/app_text_field.dart";
import "package:cisy_mobile/ui/core/reusable_components/continue_btn.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

import "../../../routing/routes.dart";
import "../view_models/signup_view_model.dart";

class SignupForm extends StatefulWidget {
  const SignupForm({super.key, required this.viewModel});

  final SignupViewModel viewModel;

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm>
    with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  DateTime? _birthDate;
  String? _countryCode; 

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await widget.viewModel.signup(
      name: _nameController.text.trim(),
      birthDate: _birthDate!,
      country: _countryCode!,
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (success && mounted) {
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
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: "Name",
                  controller: _nameController,
                  validator: SignupViewModel.validateName,
                ),
                const SizedBox(height: 16),
                AppDateField(
                  label: "Birth Date",
                  value: _birthDate,
                  onChanged: (date) => setState(() => _birthDate = date),
                  validator: SignupViewModel.validateBirthDate,
                ),
                const SizedBox(height: 16),
                AppCountryField(
                  label: "Country/Region",
                  value: _countryCode,
                  onChanged: (code) => setState(() => _countryCode = code),
                  validator: SignupViewModel.validateCountry,
                ),
                const SizedBox(height: 16),
                AppEmailField(
                  label: "Your Email",
                  hint: "Enter your email",
                  controller: _emailController,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: "Password",
                  hint: "Enter your password",
                  controller: _passwordController,
                  isPassword: true,
                  validator: SignupViewModel.validatePassword,
                ),
                if (viewModel.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    viewModel.errorMessage!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                const SizedBox(height: 80),
                ContinueButton(
                  label: "Continue",
                  isLoading: viewModel.isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}