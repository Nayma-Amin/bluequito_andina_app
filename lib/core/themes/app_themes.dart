import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Colors from andina's 2026 catalog.
class AppTheme {
  // ── Brand ───────────────────────────────────────────────────────────
  static const Color navy = Color(0xFF003756);

  /// Main actions, and headings on navy. Hard to read as text on white.
  static const Color gold = Color(0xFFDDB868);

  /// Around the product on the banner.
  static const Color paleGold = Color(0xFFF3D793);

  /// Soft background for icons, small pictures and quiet buttons.
  static const Color paleNavy = Color(0xFFE8F0F4);

  // ── Text ────────────────────────────────────────────────────────────
  static const Color textPrimary = navy;
  static const Color textSecondary = Color(0xFF44627A);
  static const Color link = Color(0xFF0A5B86);

  /// Only for actions that delete something.
  static const Color danger = Color(0xFFB3261E);
  static const Color dangerSoft = Color(0xFFFBE9E7);

  // ── Surfaces ────────────────────────────────────────────────────────
  static const Color background = Colors.white;

  /// Thin border around white cards on the white background.
  static const Color outline = Color(0xFFCFDCE4);
  static const Color inputFill = Color(0xFFEFF5F8);
  static const Color switchOff = Color(0xFFB3C3CE);

  /// Selected tabs and buttons that sit on navy.
  static const Color onNavySoft = Color(0x1FFFFFFF);

  /// Part of the order still to travel, on the gold curve.
  static const Color trackPending = Color(0xFF6F93A8);

  // ── Drawn mountains, in the cart and on the payment card ────────────
  static const Color ridgeMist = Color(0xFFD3E1E9);
  static const Color ridgeNavy = Color(0xFF0B4C72);
  static const Color ridgeBlue = Color(0xFF1F6A93);

  // ── Shapes ──────────────────────────────────────────────────────────
  static const double cardRadius = 20;
  static const double buttonRadius = 16;
  static const double sheetRadius = 26;

  // ── Status bar ──────────────────────────────────────────────────────
  static const SystemUiOverlayStyle darkStatusBar = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarBrightness: Brightness.light,
    statusBarIconBrightness: Brightness.dark,
  );
  static const SystemUiOverlayStyle lightStatusBar = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarBrightness: Brightness.dark,
    statusBarIconBrightness: Brightness.light,
  );

  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: background,
    primaryColor: navy,
    colorScheme: ColorScheme.fromSeed(
      seedColor: navy,
      primary: navy,
      secondary: gold,
      surface: background,
      onSurface: textPrimary,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: navy),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: navy),
  );
}
