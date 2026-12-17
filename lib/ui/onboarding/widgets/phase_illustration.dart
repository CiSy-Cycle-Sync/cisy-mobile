import "dart:math";

import "package:material_ui/material_ui.dart";

import "../../dashboard/cycle_phase.dart";

class PhaseIllustration extends StatefulWidget {
  const PhaseIllustration({super.key, required this.phase, this.reveal = 1});

  final CyclePhase phase;
  final double reveal; 

  @override
  State<PhaseIllustration> createState() => _PhaseIllustrationState();
}

class _PhaseIllustrationState extends State<PhaseIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        size: Size.infinite,
        painter: _PhasePainter(
          phase: widget.phase,
          t: _controller.value,
          reveal: widget.reveal,
        ),
      ),
    );
  }
}

class _PhasePainter extends CustomPainter {
  _PhasePainter({required this.phase, required this.t, required this.reveal});

  final CyclePhase phase;
  final double t; 
  final double reveal;

  Paint _fill(double alpha) =>
      Paint()..color = Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0));

  Paint _stroke(double alpha, double width) => Paint()
    ..color = Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0))
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide * 0.32;
    final scale = 0.6 + 0.4 * Curves.easeOutBack.transform(reveal.clamp(0.0, 1.0));

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);

    switch (phase) {
      case CyclePhase.menstruation:
        _menstruation(canvas, r);
      case CyclePhase.follicular:
        _follicular(canvas, r);
      case CyclePhase.ovulation:
        _ovulation(canvas, r);
      case CyclePhase.luteal:
        _luteal(canvas, r);
    }

    canvas.restore();
  }

  Path _drop(Offset p, double h) {
    final w = h * 0.62;
    return Path()
      ..moveTo(p.dx, p.dy - h / 2)
      ..cubicTo(p.dx + w * 0.15, p.dy - h * 0.2, p.dx + w / 2, p.dy + h * 0.02,
          p.dx + w / 2, p.dy + h * 0.18)
      ..arcToPoint(Offset(p.dx - w / 2, p.dy + h * 0.18),
          radius: Radius.circular(w / 2))
      ..cubicTo(p.dx - w / 2, p.dy + h * 0.02, p.dx - w * 0.15, p.dy - h * 0.2,
          p.dx, p.dy - h / 2)
      ..close();
  }

  void _menstruation(Canvas canvas, double r) {
    canvas.drawCircle(Offset.zero, r * 1.15, _fill(0.08));

    final bob = sin(t * 2 * pi) * r * 0.05;
    canvas.drawPath(_drop(Offset(0, bob - r * 0.1), r * 1.25), _fill(0.92));

    for (var i = 0; i < 4; i++) {
      final p = (t + i / 4) % 1.0;
      final x = (i.isEven ? -1 : 1) * r * (0.75 + 0.05 * i);
      final y = -r * 0.9 + p * r * 1.9;
      canvas.drawPath(_drop(Offset(x, y), r * 0.22), _fill(sin(p * pi) * 0.7));
    }
  }

  void _follicular(Canvas canvas, double r) {
    const spots = [
      (-0.45, -0.35, 0.22),
      (0.40, -0.45, 0.16),
      (0.50, 0.35, 0.20),
      (-0.35, 0.50, 0.14),
      (0.00, 0.05, 0.34), 
    ];

    for (var i = 0; i < spots.length; i++) {
      final (dx, dy, base) = spots[i];
      final grow = 0.85 + 0.15 * sin((t + i * 0.2) * 2 * pi);
      final center = Offset(dx * r * 1.4, dy * r * 1.4);
      final radius = base * r * 1.4 * grow;
      final isMain = i == spots.length - 1;

      canvas.drawCircle(center, radius, _fill(isMain ? 0.9 : 0.35));
      canvas.drawCircle(center, radius * 1.25, _stroke(isMain ? 0.6 : 0.3, 2));
    }
  }

  void _ovulation(Canvas canvas, double r) {
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1.0;
      canvas.drawCircle(
        Offset.zero,
        r * (0.45 + p * 0.85),
        _stroke((1 - p) * 0.6, 3),
      );
    }

    for (var i = 0; i < 12; i++) {
      final angle = i * pi / 6 + t * 2 * pi / 12;
      final pulse = 0.5 + 0.5 * sin(t * 4 * pi + i);
      final direction = Offset(cos(angle), sin(angle));
      canvas.drawLine(
        direction * r * 0.58,
        direction * r * (0.68 + 0.08 * pulse),
        _stroke(0.5, 3),
      );
    }

    canvas.drawCircle(Offset.zero, r * 0.42, _fill(0.95));
    canvas.drawCircle(
      Offset.zero,
      r * 0.18,
      Paint()..color = phase.color.withValues(alpha: 0.35),
    );
  }

  void _luteal(Canvas canvas, double r) {
    canvas.drawCircle(Offset.zero, r * 1.1, _fill(0.06));

    final moon = Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: r * 0.7));
    final cut = Path()
      ..addOval(Rect.fromCircle(center: Offset(r * 0.32, -r * 0.18), radius: r * 0.6));

    canvas.save();
    canvas.rotate(sin(t * 2 * pi) * 0.06);
    canvas.drawPath(Path.combine(PathOperation.difference, moon, cut), _fill(0.92));
    canvas.restore();

    const stars = [
      (0.75, -0.70, 0.00),
      (0.95, 0.15, 0.30),
      (-0.85, -0.55, 0.55),
      (0.55, 0.80, 0.75),
      (-0.70, 0.75, 0.15),
    ];
    for (final (dx, dy, shift) in stars) {
      final alpha = 0.25 + 0.75 * (0.5 + 0.5 * sin((t + shift) * 2 * pi));
      _star(canvas, Offset(dx * r, dy * r), r * 0.07, alpha);
    }
  }

  void _star(Canvas canvas, Offset p, double s, double alpha) {
    final path = Path()
      ..moveTo(p.dx, p.dy - s * 2)
      ..quadraticBezierTo(p.dx, p.dy, p.dx + s * 2, p.dy)
      ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy + s * 2)
      ..quadraticBezierTo(p.dx, p.dy, p.dx - s * 2, p.dy)
      ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy - s * 2)
      ..close();
    canvas.drawPath(path, _fill(alpha));
  }

  @override
  bool shouldRepaint(_PhasePainter old) =>
      old.t != t || old.reveal != reveal || old.phase != phase;
}