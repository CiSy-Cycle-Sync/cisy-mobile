import "package:material_ui/material_ui.dart";

import "../core/themes/app_colors.dart";

enum CyclePhase {
  menstruation("Menstrual Phase", "Menstruation", AppColors.phaseOne),
  follicular("Follicular Phase", "Follicular", AppColors.phaseTwo),
  ovulation("Ovulation Phase", "Ovulation", AppColors.phaseThree),
  luteal("Luteal Phase", "Luteal", AppColors.phaseFour);

  const CyclePhase(this.title, this.shortLabel, this.color);

  final String title;
  final String shortLabel;
  final Color color;
}
