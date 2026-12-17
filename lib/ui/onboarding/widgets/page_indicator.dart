import "package:material_ui/material_ui.dart";

class PageIndicator extends StatelessWidget {
  const PageIndicator({
    super.key,
    required this.count,
    required this.current,
    this.axis = Axis.horizontal,
    this.activeColor = Colors.black87,
    this.inactiveColor = const Color(0xFFBDBDBD),
  });

  final int count;
  final int current;
  final Axis axis;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    final vertical = axis == Axis.vertical;

    return Flex(
      direction: axis,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            margin: vertical
                ? const EdgeInsets.symmetric(vertical: 3)
                : const EdgeInsets.symmetric(horizontal: 3),
            width: vertical ? 6 : (i == current ? 22 : 6),
            height: vertical ? (i == current ? 22 : 6) : 6,
            decoration: BoxDecoration(
              color: i == current ? activeColor : inactiveColor,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}