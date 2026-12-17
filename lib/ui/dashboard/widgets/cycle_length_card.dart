import "package:material_ui/material_ui.dart";

import "../../core/themes/app_colors.dart";
import "../../core/themes/app_text_styles.dart";

class AverageCycleCard extends StatelessWidget {
  const AverageCycleCard({super.key, required this.averageDays});

  final int? averageDays; // null = no enough data

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color.fromARGB(31, 198, 104, 105),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.loop, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Average cycle length",
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 4),
                if (averageDays != null)
                  Text(
                    "$averageDays days",
                    style: AppTextStyles.heading1.copyWith(
                      fontSize: 26,
                      height: 1.2,
                      color: AppColors.menstruation,
                    ),
                  )
                else
                  Text(
                    "Log at least two periods to see this",
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
