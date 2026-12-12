import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_typography.dart';

class LightTheme {
  static ThemeData get theme {
    final textTheme = AppTypography.textTheme.apply(
      bodyColor: AppColors.lightPrimaryText,
      displayColor: AppColors.lightPrimaryText,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      scaffoldBackgroundColor: AppColors.lightBackground,

      colorScheme: const ColorScheme.light(
        primary: AppColors.lightPrimaryText,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightPrimaryText,
        onSurfaceVariant: AppColors.lightSecondaryText,
        outline: AppColors.lightBorder,
      ),

      cardColor: AppColors.lightSurface,

      dividerColor: AppColors.lightBorder,

      textTheme: textTheme,

      appBarTheme: AppBarThemeData(
        backgroundColor: AppColors.lightBackground,
        foregroundColor: AppColors.lightPrimaryText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          color: AppColors.lightPrimaryText,
          letterSpacing: 0.4,
        ),
      ),

      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.lightBorder),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.lightBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
