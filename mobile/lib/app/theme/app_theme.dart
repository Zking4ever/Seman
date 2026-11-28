import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static const String headingFont = 'SpaceGrotesk';
  static const String bodyFont = 'PlusJakartaSans';

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.cocoa,
      onSecondary: Colors.white,
      error: AppColors.sosRed,
      onError: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.primaryDark,
    );

    final textTheme = const TextTheme(
      headlineLarge: TextStyle(
        fontFamily: headingFont,
        fontSize: 30,
        fontWeight: FontWeight.w700,
        height: 36 / 30,
        letterSpacing: -0.6,
      ),
      headlineMedium: TextStyle(
        fontFamily: headingFont,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        height: 24 / 19,
        letterSpacing: -0.3,
      ),
      headlineSmall: TextStyle(
        fontFamily: headingFont,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 22 / 16,
        letterSpacing: -0.1,
      ),
      labelLarge: TextStyle(
        fontFamily: headingFont,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.25,
      ),
      labelMedium: TextStyle(
        fontFamily: headingFont,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      labelSmall: TextStyle(
        fontFamily: headingFont,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.55,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFont,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 17 / 12,
      ),
    ).apply(
      bodyColor: AppColors.primaryDark,
      displayColor: AppColors.primary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.canvas,
      fontFamily: bodyFont,
      textTheme: textTheme,
      dividerColor: AppColors.outlineSoft,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.primaryDark,
        contentTextStyle: const TextStyle(
          fontFamily: bodyFont,
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
