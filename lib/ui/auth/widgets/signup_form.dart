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
  final _birthDateController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  DateTime? _birthDate;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _nameController.dispose();
    _birthDateController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;

    setState(() {
      _birthDate = picked;
      _birthDateController.text =
          "${picked.day.toString().padLeft(2, "0")}."
          "${picked.month.toString().padLeft(2, "0")}."
          "${picked.year}";
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await widget.viewModel.signup(
      name: _nameController.text.trim(),
      birthDate: _birthDate!,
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
                AppTextField(
                  label: "Birth Date",
                  controller: _birthDateController,
                  readOnly: true,
                  onTap: _pickBirthDate,
                  validator: SignupViewModel.validateBirthDate,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: "Your Email",
                  hint: "Enter your email",
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: SignupViewModel.validateEmail,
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