import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';

/// All text uses Poppins, as in the catalog.
class AppTextStyles {
  static TextStyle _heading(double size) => GoogleFonts.poppins(
    fontSize: size,
    height: 1.18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: AppTheme.textPrimary,
  );

  static TextStyle _body(double size, FontWeight weight, [Color? color]) =>
      GoogleFonts.poppins(
        fontSize: size,
        height: 1.4,
        fontWeight: weight,
        letterSpacing: 0,
        color: color ?? AppTheme.textPrimary,
      );

  // Headings
  static final TextStyle display = _heading(28);
  static final TextStyle headline = _heading(26);
  static final TextStyle title = _heading(22);
  static final TextStyle section = _heading(19);

  // Body
  static final TextStyle bodyLarge = _body(15.5, FontWeight.w400);
  static final TextStyle bodyMedium = _body(
    14.5,
    FontWeight.w400,
    AppTheme.textSecondary,
  );
  static final TextStyle bodySmall = _body(
    13.5,
    FontWeight.w400,
    AppTheme.textSecondary,
  );

  // Labels
  static final TextStyle labelLarge = _body(16.5, FontWeight.w600);
  static final TextStyle label = _body(15.5, FontWeight.w600);
  static final TextStyle labelSmall = _body(14, FontWeight.w500);
  static final TextStyle link = _body(14, FontWeight.w600, AppTheme.link);
  static final TextStyle nav = _body(
    11.5,
    FontWeight.w400,
    AppTheme.textSecondary,
  );
}
