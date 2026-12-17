import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";

import "../../core/themes/app_text_styles.dart";

class PhasePageLayout extends StatelessWidget {
  const PhasePageLayout({
    super.key,
    required this.number,
    required this.days,
    required this.title,
    required this.description,
    this.pageOffset = 0,
    this.action,
  });

  final String number;
  final String days;
  final String title;
  final String description;
  final double pageOffset; 
  final Widget? action;

  Widget _layer({
    required double speed,
    required double fade,
    required Widget child,
  }) {
    final opacity = (1 - pageOffset.abs() * fade).clamp(0.0, 1.0);
    return Transform.translate(
      offset: Offset(0, pageOffset * speed),
      child: Opacity(opacity: opacity, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final zoom = (1 - pageOffset * 0.15).clamp(0.8, 1.2);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: 6), 
                Expanded(
                  flex: 5,
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(28, 0, 48, 24),
                    child: Transform.scale(
                      scale: zoom,
                      alignment: Alignment.topLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _layer(
                            speed: 60,
                            fade: 1.2,
                            child: Text(
                              number,
                              style: TextStyle(
                                fontFamily: AppTextStyles.heading1.fontFamily,
                                fontSize: 64,
                                fontWeight: FontWeight.w700,
                                height: 1,
                                foreground: Paint()
                                  ..style = PaintingStyle.stroke
                                  ..strokeWidth = 1.5
                                  ..color = Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _layer(
                            speed: 90,
                            fade: 1.5,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.6),
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                days,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _layer(
                            speed: 120,
                            fade: 1.8,
                            child: Text(
                              title,
                              style: AppTextStyles.heading1.copyWith(
                                color: Colors.white,
                                fontSize: 38,
                                height: 1.1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _layer(
                            speed: 150,
                            fade: 2.1,
                            child: Text(
                              description,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 16,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (action != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 0, 28, 32),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _layer(speed: 80, fade: 2, child: action!),
                    ),
                  )
                else
                  const SizedBox(height: 76),
              ],
            ),
          ],
        ),
      ),
    );
  }
}