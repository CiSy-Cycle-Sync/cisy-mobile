import "package:cisy_mobile/ui/core/reusable_components/app_country_field.dart";
import "package:cisy_mobile/ui/core/reusable_components/app_date_field.dart";
import "package:cisy_mobile/ui/core/reusable_components/app_email_field.dart";
import "package:cisy_mobile/ui/core/reusable_components/app_text_field.dart";
import "package:cisy_mobile/ui/core/reusable_components/continue_btn.dart";
import "package:material_ui/material_ui.dart";

import "../../core/themes/app_colors.dart";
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
  final _codeFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _codeController = TextEditingController();

  DateTime? _birthDate;
  String? _countryCode;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    await widget.viewModel.signup(
      name: _nameController.text.trim(),
      birthDate: _birthDate!,
      country: _countryCode!,
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  Future<void> _verify() async {
    if (!_codeFormKey.currentState!.validate()) return;
    await widget.viewModel.verifyCode(_codeController.text.trim());
  }

  void _editDetails() {
    _codeController.clear();
    widget.viewModel.editDetails();
  }

  Widget _messages(SignupViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (viewModel.errorMessage != null) ...[
          const SizedBox(height: 16),
          Text(
            viewModel.errorMessage!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        if (viewModel.infoMessage != null) ...[
          const SizedBox(height: 16),
          Text(
            viewModel.infoMessage!,
            style: TextStyle(color: Colors.grey.shade700),
          ),
        ],
      ],
    );
  }

  Widget _buildDetailsStep(SignupViewModel viewModel) {
    return Form(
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
          _messages(viewModel),
          const SizedBox(height: 80),
          ContinueButton(
            label: "Continue",
            isLoading: viewModel.isLoading,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }

  Widget _buildCodeStep(SignupViewModel viewModel) {
    return Form(
      key: _codeFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "We sent a 6-digit code to ${_emailController.text.trim()}. Enter it below to verify your email.",
            style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 24),
          AppTextField(
            label: "Code",
            hint: "Enter the code",
            controller: _codeController,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            validator: SignupViewModel.validateCode,
          ),
          _messages(viewModel),
          const SizedBox(height: 40),
          ContinueButton(
            label: "Verify",
            isLoading: viewModel.isLoading,
            onPressed: _verify,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: viewModel.isLoading ? null : viewModel.resendCode,
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            child: const Text("Resend code"),
          ),
          TextButton(
            onPressed: viewModel.isLoading ? null : _editDetails,
            style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
            child: const Text("Change details"),
          ),
        ],
      ),
    );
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
          child: viewModel.awaitingCode
              ? _buildCodeStep(viewModel)
              : _buildDetailsStep(viewModel),
        );
      },
    );
  }
}