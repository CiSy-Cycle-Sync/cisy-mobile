import "package:material_ui/material_ui.dart";
import "../themes/app_colors.dart";

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.helperText,
    this.validator,
    this.keyboardType,
    this.isPassword = false,
    this.readOnly = false,
    this.onTap,
    this.suffixIcon,
    this.autofillHints,
    this.fillColor,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helperText;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool isPassword;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffixIcon;
  final Iterable<String>? autofillHints;
  final Color? fillColor;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscure = true;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color),
      );

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          autofillHints: widget.autofillHints,
          readOnly: widget.readOnly,
          canRequestFocus: !widget.readOnly || widget.onTap != null,
          onTap: widget.onTap,
          obscureText: widget.isPassword && _obscure,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            helperText: widget.helperText,
            helperStyle: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            filled: widget.fillColor != null,
            fillColor: widget.fillColor,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            enabledBorder: _border(Colors.grey.shade300),
            focusedBorder: _border(AppColors.primary),
            errorBorder: _border(errorColor),
            focusedErrorBorder: _border(errorColor),
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.grey.shade400,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  )
                : widget.suffixIcon,
          ),
        ),
      ],
    );
  }
}
