import "package:material_ui/material_ui.dart";

import "../core/themes/app_colors.dart";

enum CyclePhase {
  menstruation("Menstrual Phase", "Menstruation", AppColors.menstruation),
  follicular("Follicular Phase", "Follicular", AppColors.follicular),
  ovulation("Ovulation Phase", "Ovulation", AppColors.ovulation),
  luteal("Luteal Phase", "Luteal", AppColors.luteal);

  const CyclePhase(this.title, this.shortLabel, this.color);

  final String title;
  final String shortLabel;
  final Color color;
}
