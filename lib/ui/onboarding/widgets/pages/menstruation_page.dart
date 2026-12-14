import "package:material_ui/material_ui.dart";
import "../../../core/themes/app_colors.dart";
import "../phase_page_layout.dart";

class MenstruationPage extends StatelessWidget {
  const MenstruationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePageLayout(
      backgroundColor: AppColors.menstruation,
      // TODO: explanation about menstruation
    );
  }
}