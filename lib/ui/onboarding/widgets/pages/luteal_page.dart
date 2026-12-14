import "package:material_ui/material_ui.dart";
import "../../../core/themes/app_colors.dart";
import "../phase_page_layout.dart";

const _syncButtonColor = Color(0xFF90231D);

class LutealPage extends StatelessWidget {
  const LutealPage({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return PhasePageLayout(
      backgroundColor: AppColors.luteal,
      // TODO: explanation about luteal phase
      action: SizedBox(
        height: 44,
        child: FilledButton(
          onPressed: onFinish,
          style: FilledButton.styleFrom(
            backgroundColor: _syncButtonColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          child: const Text("Let's Sync!"),
        ),
      ),
    );
  }
}