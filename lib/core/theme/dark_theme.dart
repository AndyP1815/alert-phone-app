import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';

class DarkTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      scaffoldBackgroundColor: AppColors.darkBackground,

      colorScheme: const ColorScheme.dark(
        primary: AppColors.darkPrimaryText,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkPrimaryText,
        outline: AppColors.darkBorder,
      ),

      cardColor: AppColors.darkSurface,

      dividerColor: AppColors.darkBorder,

      textTheme: AppTypography.textTheme.apply(
        bodyColor: AppColors.darkPrimaryText,
        displayColor: AppColors.darkPrimaryText,
      ),
    );
  }
}
