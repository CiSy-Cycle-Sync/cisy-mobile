import "package:material_ui/material_ui.dart";

import "../phase_page_layout.dart";

const _syncButtonColor = Color(0xFF90231D);

class LutealPage extends StatelessWidget {
  const LutealPage({super.key, required this.onFinish, this.pageOffset = 0});

  final VoidCallback onFinish;
  final double pageOffset;

  @override
  Widget build(BuildContext context) {
    return PhasePageLayout(
      pageOffset: pageOffset,
      number: "04",
      days: "DAYS 16–28",
      title: "Luteal Phase",
      description:
          "Progesterone rises as the body prepares for a possible pregnancy. "
          "Some people notice PMS symptoms before the next period.",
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