import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// Headings use Bricolage Grotesque, everything else uses Work Sans.
class AppTextStyles {
  static TextStyle _heading(double size) => GoogleFonts.bricolageGrotesque(
    fontSize: size,
    height: 1.1,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
    color: AppTheme.textPrimary,
  );

  static TextStyle _body(double size, FontWeight weight, [Color? color]) =>
      GoogleFonts.workSans(
        fontSize: size,
        height: 1.35,
        fontWeight: weight,
        letterSpacing: 0,
        color: color ?? AppTheme.textPrimary,
      );

  // Headings
  static final TextStyle display = _heading(32);
  static final TextStyle headline = _heading(28);
  static final TextStyle title = _heading(24);
  static final TextStyle section = _heading(20);

  // Body
  static final TextStyle bodyLarge = _body(16, FontWeight.w400);
  static final TextStyle bodyMedium = _body(
    15,
    FontWeight.w400,
    AppTheme.textSecondary,
  );
  static final TextStyle bodySmall = _body(
    14,
    FontWeight.w400,
    AppTheme.textSecondary,
  );

  // Labels
  static final TextStyle labelLarge = _body(17, FontWeight.w700);
  static final TextStyle label = _body(16, FontWeight.w600);
  static final TextStyle labelSmall = _body(14, FontWeight.w600);
  static final TextStyle link = _body(14, FontWeight.w600, AppTheme.link);
  static final TextStyle nav = _body(
    11.5,
    FontWeight.w500,
    AppTheme.textSecondary,
  );
}
