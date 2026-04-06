import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SentinelMono {
  SentinelMono._();

  static TextStyle style({
    double fontSize = 12,
    Color color = SentinelColors.textTertiary,
    FontWeight fontWeight = FontWeight.normal,
    double letterSpacing = 0,
  }) {
    return GoogleFonts.ibmPlexMono(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
    );
  }
}

class SentinelColors {
  static const background = Color(0xFF0B0F14);
  static const panel = Color(0xFF121821);
  static const panelDeep = Color(0xFF0F1620);
  static const border = Color(0x10FFFFFF);
  static const primary = Color(0xFF4DA3FF);
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
  static const textPrimary = Color(0xFFE6EDF3);
  static const textSecondary = Color(0xFF9AA4B2);
  static const textTertiary = Color(0xFF6B7280);

  SentinelColors._();
}

ThemeData buildSentinelTheme() {
  final base = ThemeData.dark();
  return base.copyWith(
    scaffoldBackgroundColor: SentinelColors.background,
    colorScheme: const ColorScheme.dark(
      surface: SentinelColors.background,
      primary: SentinelColors.primary,
    ),
    textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: SentinelColors.textPrimary,
      displayColor: SentinelColors.textPrimary,
    ),
    dividerColor: SentinelColors.border,
    cardColor: SentinelColors.panel,
  );
}
