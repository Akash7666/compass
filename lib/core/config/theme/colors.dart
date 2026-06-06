import 'package:flutter/material.dart';

/// Futuristic dark palette shared across the whole app.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0A0E1A);
  static const Color surface = Color(0xFF141824);
  static const Color compassBg = Color(0xFF0D1117);

  static const Color glowBlue = Color(0xFF00D4FF);
  static const Color glowCyan = Color(0xFF00FFC8);
  static const Color glowViolet = Color(0xFF7C5CFF);

  static const Color northRed = Color(0xFFFF3B30);

  static const Color cardBg = Color(0x1AFFFFFF);
  static const Color cardBorder = Color(0x33FFFFFF);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8A9BB5);
  static const Color textTertiary = Color(0xFF5A6B85);

  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFFD60A);
  static const Color danger = Color(0xFFFF453A);

  static const LinearGradient ringGradient = LinearGradient(
    colors: [glowCyan, glowBlue, glowViolet, glowCyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient arrowGradient = LinearGradient(
    colors: [glowCyan, glowBlue],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
