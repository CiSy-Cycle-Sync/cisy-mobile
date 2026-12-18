import "package:material_ui/material_ui.dart";
import "../../core/themes/app_colors.dart";

class DayCell extends StatelessWidget {
  const DayCell({
    super.key,
    required this.day,
    required this.isToday,
    required this.isPeriod,
    required this.isUnsaved,
    required this.isEditing,
    required this.isFuture,
    required this.onTap,
  });

  final int day;
  final bool isToday;
  final bool isPeriod;
  final bool isUnsaved; // marked in the current edit, not saved yet
  final bool isEditing;
  final bool isFuture;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    BoxDecoration? decoration;
    Color textColor = AppColors.primary.withValues(alpha: 0.7);

    if (isPeriod) {
      decoration = BoxDecoration(
        color: isUnsaved ? AppColors.secondary : AppColors.primary,
        shape: BoxShape.circle,
      );
      textColor = Colors.white;
    } else if (isToday) {
      decoration = BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 2),
      );
    } else if (isEditing && !isFuture) {
      decoration = BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      );
    }

    if (isEditing && isFuture) {
      textColor = Colors.grey.shade400;
    }

    return Center(
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: decoration,
          child: Text(
            "$day",
            style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}