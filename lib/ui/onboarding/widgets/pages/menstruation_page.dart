import "package:material_ui/material_ui.dart";

import "../phase_page_layout.dart";

class MenstruationPage extends StatelessWidget {
  const MenstruationPage({super.key, this.pageOffset = 0});

  final double pageOffset;

  @override
  Widget build(BuildContext context) {
    return PhasePageLayout(
      pageOffset: pageOffset,
      number: "01",
      days: "DAYS 1–5",
      title: "Menstruation",
      description:
          "Your period. The lining of the uterus sheds, usually for 3 to 7 days. "
          "Rest, warmth and iron-rich food can help you feel better.",
    );
  }
}