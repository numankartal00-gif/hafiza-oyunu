import 'package:flutter/material.dart';

/// Color tokens and typography styles from the "Vibrant Match Duo" design system.
class AppColors {
  AppColors._();

  static const Color surface = Color(0xFFFCF8FF);
  static const Color surfaceDim = Color(0xFFDAD5FF);
  static const Color surfaceBright = Color(0xFFFCF8FF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF6F1FF);
  static const Color surfaceContainer = Color(0xFFF0EBFF);
  static const Color surfaceContainerHigh = Color(0xFFEAE5FF);
  static const Color surfaceContainerHighest = Color(0xFFE4DFFF);

  static const Color onSurface = Color(0xFF1A163C);
  static const Color onSurfaceVariant = Color(0xFF474555);
  static const Color inverseSurface = Color(0xFF1E1B38);
  static const Color inverseOnSurface = Color(0xFFF3EEFF);

  static const Color outline = Color(0xFF787587);
  static const Color outlineVariant = Color(0xFFC8C4D8);

  static const Color primary = Color(0xFF3F20CB);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF5842E3);
  static const Color onPrimaryContainer = Color(0xFFDBD5FF);
  static const Color primaryFixed = Color(0xFFE4DFFF);
  static const Color primaryFixedDim = Color(0xFFC6BFFF);
  static const Color onPrimaryFixed = Color(0xFF160066);
  static const Color onPrimaryFixedVariant = Color(0xFF3E1ECA);

  static const Color secondary = Color(0xFFB42529);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFE5B57);
  static const Color onSecondaryContainer = Color(0xFF600009);
  static const Color secondaryFixed = Color(0xFFFFDAD7);
  static const Color secondaryFixedDim = Color(0xFFFFB3AD);

  static const Color tertiary = Color(0xFF634000);
  static const Color tertiaryContainer = Color(0xFF835600);
  static const Color tertiaryFixed = Color(0xFFFFDDB2);
  static const Color tertiaryFixedDim = Color(0xFFFFB94E);
  static const Color onTertiaryFixed = Color(0xFF291800);

  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldDark = Color(0xFF059669);
  static const Color cardBackDark = Color(0xFF3416A5);
  static const Color cardLipPrimary = Color(0xFF2B129B);
}

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle displayScore = TextStyle(
    fontSize: 44,
    fontWeight: FontWeight.w800,
    height: 48 / 44,
    letterSpacing: -0.88,
    color: AppColors.onSurface,
  );

  static const TextStyle displayScoreMobile = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w800,
    height: 38 / 34,
    letterSpacing: -0.68,
    color: AppColors.onSurface,
  );

  static const TextStyle headlineLg = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 36 / 30,
    letterSpacing: -0.3,
    color: AppColors.onSurface,
  );

  static const TextStyle headlineMd = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 30 / 24,
    letterSpacing: -0.24,
    color: AppColors.onSurface,
  );

  static const TextStyle headlineSm = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w700,
    height: 24 / 19,
    color: AppColors.onSurface,
  );

  static const TextStyle bodyLg = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 24 / 16,
    color: AppColors.onSurface,
  );

  static const TextStyle bodyMd = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle labelLg = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 18 / 14,
    letterSpacing: 0.5,
    color: AppColors.onSurface,
  );

  static const TextStyle labelMd = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 16 / 12,
    letterSpacing: 0.6,
    color: AppColors.onSurface,
  );

  static const TextStyle labelSm = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    height: 14 / 10,
    letterSpacing: 0.7,
    color: AppColors.onSurfaceVariant,
  );
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.surface,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      secondaryContainer: AppColors.secondaryContainer,
      onSecondaryContainer: AppColors.onSecondaryContainer,
      tertiary: AppColors.tertiary,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.tertiaryContainer,
      onTertiaryContainer: Color(0xFFFFD397),
      error: AppColors.error,
      onError: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
      surfaceContainerHighest: AppColors.surfaceContainerHighest,
    ),
    textTheme: const TextTheme(
      headlineLarge: AppTextStyles.headlineLg,
      headlineMedium: AppTextStyles.headlineMd,
      headlineSmall: AppTextStyles.headlineSm,
      bodyLarge: AppTextStyles.bodyLg,
      bodyMedium: AppTextStyles.bodyMd,
      labelLarge: AppTextStyles.labelLg,
      labelMedium: AppTextStyles.labelMd,
      labelSmall: AppTextStyles.labelSm,
    ),
  );
}
