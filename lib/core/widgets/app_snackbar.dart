// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';

abstract final class AppSnackbar {
  static void success(String title, String message) => _show(
    title,
    message,
    backgroundColor: const Color(0xFF162B24),
    borderColor: AppColors.green.withValues(alpha: 0.45),
    icon: Icons.check_circle_outline,
    iconColor: AppColors.green,
  );

  static void error(String title, String message) => _show(
    title,
    message,
    backgroundColor: const Color(0xFF2D1B1E),
    borderColor: AppColors.red.withValues(alpha: 0.45),
    icon: Icons.error_outline,
    iconColor: AppColors.red,
  );

  static void warning(String title, String message) => _show(
    title,
    message,
    backgroundColor: const Color(0xFF2C2316),
    borderColor: AppColors.amber.withValues(alpha: 0.45),
    icon: Icons.warning_amber_rounded,
    iconColor: AppColors.amber,
  );

  static void info(String title, String message) => _show(
    title,
    message,
    backgroundColor: const Color(0xFF172436),
    borderColor: AppColors.cyan.withValues(alpha: 0.45),
    icon: Icons.info_outline,
    iconColor: AppColors.cyan,
  );

  static void _show(
    String title,
    String message, {
    required Color backgroundColor,
    required Color borderColor,
    required IconData icon,
    required Color iconColor,
  }) {
    if (Get.testMode && Get.overlayContext == null) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor,
      colorText: AppColors.text,
      borderColor: borderColor,
      borderWidth: 1,
      margin: const EdgeInsets.all(14),
      borderRadius: 10,
      icon: Icon(icon, color: iconColor),
      duration: const Duration(seconds: 3),
    );
  }
}
