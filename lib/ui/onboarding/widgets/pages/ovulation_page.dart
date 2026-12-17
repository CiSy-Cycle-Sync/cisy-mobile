import "package:material_ui/material_ui.dart";

import "../phase_page_layout.dart";

class OvulationPage extends StatelessWidget {
  const OvulationPage({super.key, this.pageOffset = 0});

  final double pageOffset;

  @override
  Widget build(BuildContext context) {
    return PhasePageLayout(
      pageOffset: pageOffset,
      number: "03",
      days: "DAYS 13–15",
      title: "Ovulation",
      description:
          "An egg is released from the ovary, usually around the middle of "
          "the cycle. This is the most fertile time.",
    );
  }
}