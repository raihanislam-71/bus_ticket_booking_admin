// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/theme/app_theme.dart';
import 'features/admin/controllers/admin_controller.dart';
import 'features/admin/views/admin_shell.dart';
import 'features/analytics/controllers/analytics_controller.dart';
import 'features/coupons/controllers/coupons_controller.dart';
import 'features/payments/controllers/payments_controller.dart';

void main() {
  Get.put(AdminController());
  Get.put(AnalyticsController());
  Get.put(PaymentsController());
  Get.put(CouponsController());
  runApp(const RaiBusAdminApp());
}

class RaiBusAdminApp extends StatelessWidget {
  const RaiBusAdminApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'Rai Bus Admin',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    home: const AdminShell(),
  );
}
