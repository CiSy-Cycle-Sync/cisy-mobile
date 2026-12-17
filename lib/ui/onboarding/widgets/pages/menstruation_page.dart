import "package:material_ui/material_ui.dart";

import "../phase_page_layout.dart";

class MenstruationPage extends StatelessWidget {
  const MenstruationPage({super.key, this.pageOffset = 0});

  final double pageOffset;

  @override
  Widget build(BuildContext context) {
    return PhasePageLayout(
      pageOffset: pageOffset,
      days: "DAYS 1–5",
      title: "Menstruation",
      description:
        "Your period. The lining of the uterus sheds, usually for 3 to 7 days.",
      details: const [
        ("Hormones", "Estrogen and progesterone are low"),
        ("Symptoms", "Cramps, tiredness, lower back pain"),
        ("Also common", "Migraines, digestive changes, dizziness"),

      ],    
    );
  }
}