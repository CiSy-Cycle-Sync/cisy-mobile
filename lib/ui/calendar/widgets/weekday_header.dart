import "package:material_ui/material_ui.dart";

import "../../core/themes/app_colors.dart";

const _weekdays = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"];

class WeekdayHeader extends StatelessWidget {
  const WeekdayHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      color: AppColors.primary,
      child: Row(
        children: [
          for (final day in _weekdays)
            Expanded(
              child: Container(
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  border: Border(right: BorderSide(color: Color(0x33FFFFFF))),
                ),
                child: Text(
                  day,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}