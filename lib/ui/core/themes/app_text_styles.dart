import "package:google_fonts/google_fonts.dart";
import "package:material_ui/material_ui.dart";

import "app_colors.dart";

class AppTextStyles {
  //Heading 1 — Outfit 60/72
  static TextStyle get heading1 => GoogleFonts.outfit(
        fontSize: 60,
        height: 72 / 60,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
      );

  // CiSy logo text - Outfit 24
  static TextStyle get logoText => GoogleFonts.outfit(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: AppColors.primary,
      );

  // M3/title/medium-emphasized — 16/24
  static TextStyle get titleMediumEmphasized => GoogleFonts.roboto(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.15,
      color: Colors.black,
    );
}