// ignore_for_file: deprecated_member_use
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/bindings/initial_binding.dart';
import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/admin/controllers/admin_controller.dart';
import 'features/admin/views/admin_shell.dart';
import 'features/auth/views/admin_login_view.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const RaiBusAdminApp());
}

class RaiBusAdminApp extends StatelessWidget {
  const RaiBusAdminApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'Rai Bus Admin',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    initialBinding: InitialBinding(),
    home: GetBuilder<AdminController>(
      builder: (c) {
        if (c.isRestoringSession) {
          return const Scaffold(
            backgroundColor: AppColors.sidebar,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return c.isLoggedIn ? const AdminShell() : const AdminLoginView();
      },
    ),
  );
}
