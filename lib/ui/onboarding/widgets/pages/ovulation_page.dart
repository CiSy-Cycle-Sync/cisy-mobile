import "package:material_ui/material_ui.dart";

import "../phase_page_layout.dart";

class OvulationPage extends StatelessWidget {
  const OvulationPage({super.key, this.pageOffset = 0});

  final double pageOffset;

  @override
  Widget build(BuildContext context) {
    return PhasePageLayout(
      pageOffset: pageOffset,
      days: "DAYS 13–15",
      title: "Ovulation",
      description:
        "An egg is released from the ovary. This is the most fertile time.",
      details: const [
        ("Hormones", "LH surges, estrogen peaks"),
        ("Symptoms", "Mild pelvic pain, more discharge, higher libido"),
        ("Also common", "One-sided pelvic pain, headaches"),
      ],
    );
  }
}