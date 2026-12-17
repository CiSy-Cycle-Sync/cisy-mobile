import "package:material_ui/material_ui.dart";

import "app_text_field.dart";

/// Text field for email addresses: email keyboard, autofill and format check.
class AppEmailField extends StatelessWidget {
  const AppEmailField({
    super.key,
    required this.controller,
    this.label = "Email",
    this.hint,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool readOnly;

  // Basic format check only, the real verification happens via Clerk
  static final _pattern = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$");

  static String? validate(String? value) {
    if (value == null || value.trim().isEmpty) return "Enter your email";
    if (!_pattern.hasMatch(value.trim())) return "Enter a valid email";
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: label,
      hint: hint,
      controller: controller,
      readOnly: readOnly,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      validator: validate,
    );
  }
}
