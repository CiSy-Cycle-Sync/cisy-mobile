import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";

import "../../../core/themes/app_colors.dart";
import "../../../core/themes/app_text_styles.dart";

const _cisyLogo = "assets/images/app_logo.png";

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.onMore});

  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(_cisyLogo, height: 32),
                  const SizedBox(width: 2),
                  Text(
                    "CiSy",
                    style: AppTextStyles.logoText,
                  ),
                ],
              ),
              const SizedBox(height: 48),
              Text(
                "Welcome\nto CiSy!",
                style: AppTextStyles.heading1,
              ),
              const SizedBox(height: 16),
              Text(
                "Cycle Syncing? You're at the right place!\n"
                "Track your cycle, view your symptoms\n"
                "and get your cycle phase!",
                style: AppTextStyles.titleMediumEmphasized,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: onMore,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 52,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text("More"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}