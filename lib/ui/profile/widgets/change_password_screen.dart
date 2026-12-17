import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

import "../../core/reusable_components/app_text_field.dart";
import "../../core/reusable_components/continue_btn.dart";
import "../change_password_view_model.dart";

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, required this.viewModel});

  final ChangePasswordViewModel viewModel;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validateConfirm(String? value) =>
      value != _newController.text ? "Passwords don't match" : null;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await widget.viewModel.changePassword(
      currentPassword: _currentController.text,
      newPassword: _newController.text,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password updated")),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final viewModel = widget.viewModel;

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: const Text(
              "Change Password",
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: "Current Password",
                    hint: "Enter your current password",
                    controller: _currentController,
                    isPassword: true,
                    autofillHints: const [AutofillHints.password],
                    validator: ChangePasswordViewModel.validateCurrentPassword,
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    label: "New Password",
                    hint: "Enter a new password",
                    controller: _newController,
                    isPassword: true,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: ChangePasswordViewModel.validateNewPassword,
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    label: "Confirm New Password",
                    hint: "Enter the new password again",
                    controller: _confirmController,
                    isPassword: true,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: _validateConfirm,
                  ),
                  if (viewModel.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      viewModel.errorMessage!,
                      style:
                          TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 40),
                  ContinueButton(
                    label: "Save",
                    isLoading: viewModel.isLoading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}