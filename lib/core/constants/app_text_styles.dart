// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static const pageTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
  );
  static const sectionTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );
  static const body = TextStyle(fontSize: 13, color: AppColors.muted);
  static const data = TextStyle(
    fontFamily: 'monospace',
    fontSize: 12,
    color: AppColors.blueLight,
  );
}
