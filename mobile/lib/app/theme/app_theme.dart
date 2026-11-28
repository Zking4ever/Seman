import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static const String headingFont = 'SpaceGrotesk';
  static const String bodyFont = 'PlusJakartaSans';

  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.obsidian,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.obsidian,
          onPrimary: Colors.white,
          secondary: AppColors.lime,
          onSecondary: AppColors.obsidian,
          tertiary: AppColors.scarlet,
          surface: AppColors.surface,
        );

    final textTheme =
        TextTheme(
          headlineLarge: const TextStyle(
            fontFamily: headingFont,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            height: 34 / 28,
            letterSpacing: -0.56,
          ),
          headlineMedium: const TextStyle(
            fontFamily: headingFont,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            height: 26 / 20,
            letterSpacing: -0.2,
          ),
          labelLarge: const TextStyle(
            fontFamily: headingFont,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.28,
          ),
          labelMedium: const TextStyle(
            fontFamily: headingFont,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.48,
          ),
          labelSmall: const TextStyle(
            fontFamily: headingFont,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
          ),
          bodyLarge: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
          bodyMedium: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 20 / 14,
          ),
          bodySmall: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            height: 16 / 12,
          ),
        ).apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.canvas,
      fontFamily: bodyFont,
      textTheme: textTheme,
    );
  }
}
