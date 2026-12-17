import "package:material_ui/material_ui.dart";

import "../phase_page_layout.dart";

class FollicularPage extends StatelessWidget {
  const FollicularPage({super.key, this.pageOffset = 0});

  final double pageOffset;

  @override
  Widget build(BuildContext context) {
    return PhasePageLayout(
      pageOffset: pageOffset,
      number: "02",
      days: "DAYS 6–12",
      title: "Follicular Phase",
      description:
          "After your period, follicles in the ovaries start to grow and "
          "estrogen rises. Many people feel more energy and focus.",
    );
  }
}