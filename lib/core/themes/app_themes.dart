import 'package:flutter/material.dart';

class AppTheme {
  // ── Brand ───────────────────────────────────────────────────────────
  static const Color navy = Color(0xFF0C2D69);
  static const Color teal = Color(0xFF18B4C7);
  static const Color deepTeal = Color(0xFF0F6F94);
  static const Color aqua = Color(0xFFDDF4F7);

  /// Main actions only (buttons, active tab, current order status).
  static const Color yellow = Color(0xFFFEEE00);

  // ── Text ────────────────────────────────────────────────────────────
  static const Color textPrimary = navy;
  static const Color textSecondary = Color(0xFF4B628F);
  static const Color link = Color(0xFF0D6386);

  /// Only for actions that delete something.
  static const Color danger = Color(0xFFB3261E);
  static const Color dangerSoft = Color(0xFFFBE9E7);

  // ── Surfaces ────────────────────────────────────────────────────────
  static const Color background = Colors.white;

  /// Thin border around white cards on the white background.
  static const Color outline = Color(0xFFD8E4EC);
  static const Color inputFill = Color(0xFFEFF6F9);
  static const Color switchOff = Color(0xFFB9C6DA);

  // ── Thumbnail tints ──────────────────────────────────────────────
  static const Color tintCoffee = Color(0xFFFFF8A8);
  static const Color tintLilac = Color(0xFFE7E2F5);
  static const Color tintGreen = Color(0xFFE3F3DD);

  // ── Drawn mountains, in the cart and on the payment card ────────────
  static const Color ridgeMist = Color(0xFFBFEAF0);
  static const Color ridgeNavy = Color(0xFF164391);

  static const Color shadow = Color(0x2E0C2D69);

  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: background,
    primaryColor: navy,
    colorScheme: ColorScheme.fromSeed(
      seedColor: teal,
      primary: navy,
      secondary: teal,
      surface: background,
      onSurface: textPrimary,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: navy),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: navy),
  );
}
