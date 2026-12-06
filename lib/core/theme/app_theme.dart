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

  static flutter.ThemeData get light => flutter.ThemeData(
    brightness: flutter.Brightness.light,
    scaffoldBackgroundColor: const flutter.Color(0xFFF4F6FB),
    colorScheme: const flutter.ColorScheme.light(
      primary: AppColors.blue,
      secondary: AppColors.amber,
      surface: flutter.Color(0xFFFFFFFF),
      error: AppColors.danger,
    ),
    fontFamily: 'Roboto',
    cardColor: const flutter.Color(0xFFFFFFFF),
    dividerColor: const flutter.Color(0xFFDDE2EC),
    inputDecorationTheme: flutter.InputDecorationTheme(
      filled: true,
      fillColor: const flutter.Color(0xFFF8FAFD),
      contentPadding: const flutter.EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: flutter.OutlineInputBorder(
        borderRadius: const flutter.BorderRadius.all(
          flutter.Radius.circular(10),
        ),
        borderSide: const flutter.BorderSide(color: flutter.Color(0xFFDDE2EC)),
      ),
      enabledBorder: flutter.OutlineInputBorder(
        borderRadius: const flutter.BorderRadius.all(
          flutter.Radius.circular(10),
        ),
        borderSide: const flutter.BorderSide(color: flutter.Color(0xFFDDE2EC)),
      ),
    ),
  );
}
