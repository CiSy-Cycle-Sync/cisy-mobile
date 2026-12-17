import "package:country_picker/country_picker.dart";
import "package:material_ui/material_ui.dart";

/// ISO, exp: "FI"
class AppCountryField extends StatelessWidget {
  const AppCountryField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.validator,
    this.enabled = true,
    this.hint = "Select your country",
  });

  final String label;
  final String? value; // ISO kodu
  final ValueChanged<String> onChanged;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final String hint;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color),
      );

  void _pick(BuildContext context, FormFieldState<String> field) {
    showCountryPicker(
      context: context,
      countryListTheme: CountryListThemeData(
        backgroundColor: Colors.white,
        flagSize: 24,
        bottomSheetHeight: MediaQuery.sizeOf(context).height * 0.8,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        textStyle: const TextStyle(fontSize: 16, color: Colors.black87),
        searchTextStyle: const TextStyle(fontSize: 16),
      ),
      onSelect: (country) {
        field.didChange(country.countryCode);
        onChanged(country.countryCode);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;

    return FormField<String>(
      key: ValueKey(value), 
      initialValue: value,
      validator: validator,
      builder: (field) {
        final country =
            field.value == null ? null : CountryService().findByCode(field.value);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: enabled ? () => _pick(context, field) : null,
              borderRadius: BorderRadius.circular(10),
              child: InputDecorator(
                isEmpty: country == null,
                decoration: InputDecoration(
                  enabled: enabled,
                  hintText: hint,
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  errorText: field.errorText,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  enabledBorder: _border(Colors.grey.shade300),
                  disabledBorder: _border(Colors.grey.shade300),
                  errorBorder: _border(errorColor),
                  focusedErrorBorder: _border(errorColor),
                  suffixIcon: enabled
                      ? Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600)
                      : null,
                ),
                child: country == null
                    ? null
                    : Text(
                        "${country.flagEmoji}  ${country.name}",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black87,                        ),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}