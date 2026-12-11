import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';

class LightTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      scaffoldBackgroundColor: AppColors.lightBackground,

      colorScheme: const ColorScheme.light(
        primary: AppColors.lightPrimaryText,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightPrimaryText,
        outline: AppColors.lightBorder,
      ),

      cardColor: AppColors.lightSurface,

      dividerColor: AppColors.lightBorder,

      textTheme: AppTypography.textTheme.apply(
        bodyColor: AppColors.lightPrimaryText,
        displayColor: AppColors.lightPrimaryText,
      ),
    );
  }
}

