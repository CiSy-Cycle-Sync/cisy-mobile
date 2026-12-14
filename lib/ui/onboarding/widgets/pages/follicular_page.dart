import "package:material_ui/material_ui.dart";
import "../../../core/themes/app_colors.dart";
import "../phase_page_layout.dart";

class FollicularPage extends StatelessWidget {
  const FollicularPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePageLayout(
      backgroundColor: AppColors.follicular,
      // TODO: explanation about follicular phase
    );
  }
}