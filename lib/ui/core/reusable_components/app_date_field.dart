import "package:material_ui/material_ui.dart";

import "app_text_field.dart";

/// Date field that opens a date picker on tap.
/// Pass `onChanged: null` to show the date locked (read-only).
class AppDateField extends StatefulWidget {
  const AppDateField({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
    this.validator,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime>? onChanged;
  final FormFieldValidator<String>? validator;

  static String format(DateTime date) {
    final day = date.day.toString().padLeft(2, "0");
    final month = date.month.toString().padLeft(2, "0");
    return "$day.$month.${date.year}";
  }

  @override
  State<AppDateField> createState() => _AppDateFieldState();
}

class _AppDateFieldState extends State<AppDateField> {
  late final _controller = TextEditingController(text: _text(widget.value));

  static String _text(DateTime? date) =>
      date == null ? "" : AppDateField.format(date);

  @override
  void didUpdateWidget(AppDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _controller.text = _text(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.value ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked == null || !mounted) return;

    widget.onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onChanged != null;

    return AppTextField(
      label: widget.label,
      controller: _controller,
      validator: widget.validator,
      readOnly: true,
      onTap: isEnabled ? _pickDate : null,
      suffixIcon: isEnabled
          ? Icon(Icons.calendar_today_outlined, color: Colors.grey.shade400)
          : null,
    );
  }
}
