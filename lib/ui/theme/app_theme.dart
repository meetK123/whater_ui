import 'package:flutter/material.dart';

import '../../core/models/weather_models.dart';

abstract final class AppTheme {
  static const Color bgDark = Color(0xFF0A0E17);
  static const Color bgSurface = Color(0xFF131926);
  static const Color textPrimary = Color(0xFFF4F7FB);
  static const Color textSecondary = Color(0xFFA6B2C6);
  static const Color glassBorder = Color(0x2EFFFFFF);

  // Risk tier accents
  static const Color chillAccent = Color(0xFF4BE3B5);
  static const Color uncertainAccent = Color(0xFFFFB547);
  static const Color severeAccent = Color(0xFFFF5E6C);

  static Color accentForTier(RiskTier tier) {
    switch (tier) {
      case RiskTier.chill:
        return chillAccent;
      case RiskTier.uncertain:
        return uncertainAccent;
      case RiskTier.severe:
        return severeAccent;
    }
  }

  static List<Color> gradientFor({
    required RiskTier tier,
    required CharacterMood mood,
    required int hourOfDay,
  }) {
    final bool isNight = hourOfDay < 6 || hourOfDay >= 19;

    if (tier == RiskTier.severe || mood == CharacterMood.stormAlert) {
      return isNight
          ? const [Color(0xFF120B18), Color(0xFF2B1329), Color(0xFF141824)]
          : const [Color(0xFF1D1426), Color(0xFF3E1D2F), Color(0xFF1A2233)];
    }

    if (mood == CharacterMood.umbrellaReady || tier == RiskTier.uncertain) {
      return isNight
          ? const [Color(0xFF0A101F), Color(0xFF1A243D), Color(0xFF101926)]
          : const [Color(0xFF122036), Color(0xFF243B55), Color(0xFF172638)];
    }

    if (mood == CharacterMood.sweating) {
      return isNight
          ? const [Color(0xFF1D1214), Color(0xFF361F1B), Color(0xFF14131E)]
          : const [Color(0xFF2C1612), Color(0xFF5A2B18), Color(0xFF1A1E2E)];
    }

    if (mood == CharacterMood.shivering) {
      return isNight
          ? const [Color(0xFF07131E), Color(0xFF11293E), Color(0xFF0A1421)]
          : const [Color(0xFF0E2235), Color(0xFF1D4260), Color(0xFF122334)];
    }

    return isNight
        ? const [Color(0xFF090D1A), Color(0xFF121C33), Color(0xFF0C1220)]
        : const [Color(0xFF0E1B2E), Color(0xFF19354F), Color(0xFF0E1D2D)];
  }

  static ThemeData buildDarkTheme() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: chillAccent,
        secondary: uncertainAccent,
        error: severeAccent,
        surface: bgSurface,
        onSurface: textPrimary,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
    );
  }
}
