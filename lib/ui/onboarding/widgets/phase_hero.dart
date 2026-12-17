import "dart:math";

import "package:material_ui/material_ui.dart";

const _dir = "assets/images/octopus";
const _body = "$_dir/octopus_body.png";
const _eyes = "$_dir/octopus_eyes.png";
const _armRed = "$_dir/octopus_arm_red.png";
const _armPink = "$_dir/octopus_arm_pink.png";
const _drop = "$_dir/octopus_drop.png";
const _egg = "$_dir/octopus_egg.png";

const _redRoot = Offset(467, 765);
const _redTip = Offset(290, 915);
const _pinkRoot = Offset(557, 765);
const _pinkTip = Offset(734, 915);
const _eyeLine = 458.0;

final _redDirection = atan2(_redTip.dy - _redRoot.dy, _redTip.dx - _redRoot.dx);
final _pinkDirection = atan2(_pinkTip.dy - _pinkRoot.dy, _pinkTip.dx - _pinkRoot.dx);

double _lerp(double a, double b, double t) => a + (b - a) * t;

class PhaseHero extends StatefulWidget {
  const PhaseHero({super.key, required this.pageController});

  final PageController pageController;

  @override
  State<PhaseHero> createState() => _PhaseHeroState();
}

class _PhaseHeroState extends State<PhaseHero> with TickerProviderStateMixin {
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  late final AnimationController _entry = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..forward();

  double get _page {
    final controller = widget.pageController;
    if (controller.hasClients && controller.position.haveDimensions) {
      return controller.page ?? 0;
    }
    return 0;
  }

  @override
  void dispose() {
    _time.dispose();
    _entry.dispose();
    super.dispose();
  }

  Alignment _pivot(Offset p) => Alignment(p.dx / 512 - 1, p.dy / 512 - 1);

  Widget _layer(String asset, double size) =>
      Image.asset(asset, width: size, height: size, fit: BoxFit.fill);

  Matrix4 _stretchMatrix(double direction, double stretch, double angle) {
    return Matrix4.rotationZ(angle + direction)
      ..multiply(Matrix4.diagonal3Values(stretch, 1, 1))
      ..multiply(Matrix4.rotationZ(-direction));
  }

  Offset _transform(
    Offset point,
    Offset root,
    double direction,
    double stretch,
    double angle,
  ) {
    final v = point - root;
    final x1 = v.dx * cos(-direction) - v.dy * sin(-direction);
    final y1 = v.dx * sin(-direction) + v.dy * cos(-direction);
    final x2 = x1 * stretch;
    final a = angle + direction;
    return root + Offset(x2 * cos(a) - y1 * sin(a), x2 * sin(a) + y1 * cos(a));
  }

  Widget _arm(
    String asset,
    double size,
    Offset root,
    double direction,
    double stretch,
    double angle, {
    required bool left,
  }) {
    return ClipRect(
      clipper: _HalfClipper(left: left),
      child: Transform(
        alignment: _pivot(root),
        transform: _stretchMatrix(direction, stretch, angle),
        child: _layer(asset, size),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screen = constraints.biggest;

        final welcomeSize = screen.width * 1.05;
        final welcomeCenterY = screen.height - welcomeSize * 0.05;

        final phaseSize = screen.width * 0.62;
        final phaseCenterY = screen.height * 0.3;

        return AnimatedBuilder(
          animation: Listenable.merge([_time, _entry]),
          builder: (context, _) {
            final page = _page;
            final t = _time.value;

            final move = Curves.easeInOutCubic.transform(page.clamp(0.0, 1.0));
            final s = _lerp(welcomeSize, phaseSize, move);
            final centerY = _lerp(welcomeCenterY, phaseCenterY, move);
            final k = s / 1024;

            final reveal = Curves.easeIn.transform(page.clamp(0.0, 1.0));
            final p = (page - 1).clamp(0.0, 3.0);
            double near(int j) => (1 - (p - j).abs()).clamp(0.0, 1.0) * reveal;
            final wm = near(0), wf = near(1), wo = near(2), wl = near(3);

            final dip = sin((p - p.floorToDouble()) * pi);
            final groupScale = 1 - 0.15 * dip;
            final bob = sin(t * 2 * pi) * s * 0.02;
            final entryOffset = (1 -
                    Curves.easeOutBack.transform(_entry.value.clamp(0.0, 1.0))) *
                welcomeSize *
                0.5;

            //Menstruation
            final redGrow = Curves.easeOut.transform((wm / 0.6).clamp(0.0, 1.0));
            final redStretch = 1 + 0.22 * redGrow;
            final redAngle = -0.2 * redGrow;
            final redTip =
                _transform(_redTip, _redRoot, _redDirection, redStretch, redAngle) * k;
            final dropGrow =
                Curves.easeOutBack.transform(((wm - 0.4) / 0.6).clamp(0.0, 1.0));
            final dropW = 1024 * k * 0.13 * dropGrow * (1 + 0.04 * sin(t * 4 * pi));
            final dropH = dropW * 1.3;

            //Follicular
            final pinkGrow = Curves.easeOut.transform((wf / 0.6).clamp(0.0, 1.0));
            final pinkStretch = 1 + 0.22 * pinkGrow;
            final pinkAngle = 0.2 * pinkGrow;
            final pinkTip = _transform(
                  _pinkTip,
                  _pinkRoot,
                  _pinkDirection,
                  pinkStretch,
                  pinkAngle,
                ) *
                k;
            final eggForm =
                Curves.easeOutBack.transform(((wf - 0.4) / 0.6).clamp(0.0, 1.0));

            // Ovulation
            final above = const Offset(512, -60) * k;
            final eggWeight = eggForm + wo + wl;
            final eggCenter = eggWeight > 0
                ? (pinkTip * eggForm + above * (wo + wl)) / eggWeight
                : above;
            final eggSize = 1024 *
                k *
                (0.17 * eggForm + 0.2 * wo + 0.08 * wl) *
                (1 + 0.04 * sin(t * 4 * pi));
            final eggOpacity = eggWeight.clamp(0.0, 1.0) *
                (1 - 0.5 * (eggWeight > 0 ? wl / eggWeight : 0));

            // Luteal
            var eyeOpen = 1 - 0.85 * wl;
            final cycle = t % 1.0;
            if (cycle > 0.48 && cycle < 0.5) eyeOpen *= 0.1;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ParticlesPainter(page: page, t: t),
                  ),
                ),
                Positioned(
                  left: (screen.width - s) / 2,
                  top: centerY - s / 2 + bob + entryOffset,
                  width: s,
                  height: s,
                  child: Transform.scale(
                    scale: groupScale,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _layer(_body, s),
                        Transform(
                          alignment: Alignment(0, _eyeLine / 512 - 1),
                          transform: Matrix4.diagonal3Values(1, eyeOpen, 1),
                          child: _layer(_eyes, s),
                        ),
                        _arm(
                          _armRed,
                          s,
                          _redRoot,
                          _redDirection,
                          redStretch,
                          redAngle,
                          left: true,
                        ),
                        _arm(
                          _armPink,
                          s,
                          _pinkRoot,
                          _pinkDirection,
                          pinkStretch,
                          pinkAngle,
                          left: false,
                        ),

                        if (dropGrow > 0.01)
                          Positioned(
                            left: redTip.dx - dropW / 2,
                            top: redTip.dy - dropH * 0.15,
                            width: dropW,
                            height: dropH,
                            child: Image.asset(_drop, fit: BoxFit.fill),
                          ),

                        Positioned.fill(
                          child: CustomPaint(
                            painter: _OverlayPainter(
                              eggCenter: eggCenter,
                              eggSize: eggSize,
                              wo: wo,
                              wl: wl,
                              t: t,
                            ),
                          ),
                        ),

                        if (eggSize > 1)
                          Positioned(
                            left: eggCenter.dx - eggSize / 2,
                            top: eggCenter.dy - eggSize / 2,
                            width: eggSize,
                            height: eggSize,
                            child: Opacity(
                              opacity: eggOpacity.clamp(0.0, 1.0),
                              child: Image.asset(_egg, fit: BoxFit.fill),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _HalfClipper extends CustomClipper<Rect> {
  const _HalfClipper({required this.left});

  final bool left;

  @override
  Rect getClip(Size size) => left
      ? Rect.fromLTRB(-size.width, -size.height, size.width / 2, size.height * 3)
      : Rect.fromLTRB(size.width / 2, -size.height, size.width * 2, size.height * 3);

  @override
  bool shouldReclip(_HalfClipper old) => old.left != left;
}

class _ParticlesPainter extends CustomPainter {
  _ParticlesPainter({required this.page, required this.t});

  final double page;
  final double t;

  double _rnd(int i, int salt) {
    final v = sin(i * 12.9898 + salt * 78.233) * 43758.5453;
    return v - v.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final fade = Curves.easeOut.transform(page.clamp(0.0, 1.0));
    if (fade <= 0) return;

    for (var i = 0; i < 28; i++) {
      final depth = 0.3 + 0.7 * _rnd(i, 1);
      final speed = _rnd(i, 2) > 0.5 ? 2 : 1;
      final progress = (t * speed + _rnd(i, 3)) % 1.0;
      final x = _rnd(i, 4) * size.width + sin(t * 2 * pi + i) * 6;
      var y = size.height * (1.05 - progress * 1.1) -
          page * size.height * 0.2 * depth;
      y = ((y % size.height) + size.height) % size.height;

      canvas.drawCircle(
        Offset(x, y),
        1.2 + 2.4 * depth,
        Paint()
          ..color = Colors.white.withValues(
            alpha: ((0.1 + 0.3 * depth) * fade * sin(progress * pi))
                .clamp(0.0, 1.0),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlesPainter old) => true;
}

class _OverlayPainter extends CustomPainter {
  _OverlayPainter({
    required this.eggCenter,
    required this.eggSize,
    required this.wo,
    required this.wl,
    required this.t,
  });

  final Offset eggCenter;
  final double eggSize;
  final double wo;
  final double wl;
  final double t;

  Paint _white(double alpha) =>
      Paint()..color = Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    if (wo > 0.01 && eggSize > 1) {
      for (var j = 0; j < 3; j++) {
        final q = (t * 2 + j / 3) % 1.0;
        canvas.drawCircle(
          eggCenter,
          eggSize / 2 * (1.2 + q * 1.6),
          _white((1 - q) * 0.8 * wo)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
    }

    if (wl > 0.01) {
      final moonCenter = Offset(size.width * 0.16, size.height * 0.14);
      final moon = Path()
        ..addOval(Rect.fromCircle(center: moonCenter, radius: size.width * 0.07));
      final cut = Path()
        ..addOval(Rect.fromCircle(
          center: moonCenter + Offset(size.width * 0.03, -size.width * 0.02),
          radius: size.width * 0.06,
        ));
      canvas.drawPath(
        Path.combine(PathOperation.difference, moon, cut),
        _white(wl),
      );

      const stars = [(0.85, 0.12), (0.08, 0.38), (0.9, 0.42)];
      for (var j = 0; j < stars.length; j++) {
        final (sx, sy) = stars[j];
        final p = Offset(sx * size.width, sy * size.height);
        final r = size.width * 0.018;
        final twinkle = 0.3 + 0.7 * (0.5 + 0.5 * sin(t * 4 * pi + j * 1.7));
        final star = Path()
          ..moveTo(p.dx, p.dy - r * 2)
          ..quadraticBezierTo(p.dx, p.dy, p.dx + r * 2, p.dy)
          ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy + r * 2)
          ..quadraticBezierTo(p.dx, p.dy, p.dx - r * 2, p.dy)
          ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy - r * 2)
          ..close();
        canvas.drawPath(star, _white(wl * twinkle));
      }
    }
  }

  @override
  bool shouldRepaint(_OverlayPainter old) => true;
}