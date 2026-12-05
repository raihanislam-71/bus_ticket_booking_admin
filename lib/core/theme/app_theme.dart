// ignore_for_file: deprecated_member_use
// GetMaterialApp consumes ThemeData from Flutter's material library.
import 'package:flutter/material.dart' as flutter;

import '../constants/app_colors.dart';

abstract final class AppTheme {
  static flutter.ThemeData get dark => flutter.ThemeData(
    brightness: flutter.Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const flutter.ColorScheme.dark(
      primary: AppColors.blue,
      secondary: AppColors.amber,
      surface: AppColors.card,
      error: AppColors.red,
    ),
    fontFamily: 'Roboto',
    cardColor: AppColors.card,
    dividerColor: AppColors.border,
    inputDecorationTheme: flutter.InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const flutter.EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: flutter.OutlineInputBorder(
        borderRadius: const flutter.BorderRadius.all(
          flutter.Radius.circular(10),
        ),
        borderSide: const flutter.BorderSide(color: AppColors.border),
      ),
      enabledBorder: flutter.OutlineInputBorder(
        borderRadius: const flutter.BorderRadius.all(
          flutter.Radius.circular(10),
        ),
        borderSide: const flutter.BorderSide(color: AppColors.border),
      ),
    ),
  );
}
