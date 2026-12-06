// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/admin_controller.dart';

class AdminProfileTile extends StatelessWidget {
  const AdminProfileTile({
    super.key,
    required this.controller,
    required this.onLogout,
  });

  final AdminController controller;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final accent = controller.isMainAdmin ? AppColors.amber : AppColors.blue;
    final roleColor =
        controller.isMainAdmin ? AppColors.amber : AppColors.muted;

    return Builder(
      builder: (btnContext) => Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.outlineVariant),
        ),
        child: InkWell(
          onTap: () => _showAnchoredMenu(btnContext),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: accent.withValues(alpha: 0.2),
                  child: Text(
                    controller.currentAdminInitials,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: controller.isMainAdmin
                          ? AppColors.amber
                          : AppColors.blueLight,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.currentAdminName,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        controller.currentAdminRole,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: roleColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAnchoredMenu(BuildContext btnContext) async {
    final box = btnContext.findRenderObject() as RenderBox;
    final overlay =
        Overlay.of(btnContext).context.findRenderObject() as RenderBox;
    final offset = box.localToGlobal(Offset.zero, ancestor: overlay);
    final width = box.size.width;

    final selected = await showMenu<String>(
      context: btnContext,
      color: AppColors.card,
      elevation: 10,
      constraints: BoxConstraints.tightFor(width: width),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.outlineVariant),
      ),
      position: RelativeRect.fromRect(
        Rect.fromLTWH(offset.dx, offset.dy - 160, width, box.size.height),
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem<String>(
          value: 'theme',
          height: 44,
          child: Row(
            children: [
              Icon(
                controller.isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                size: 18,
                color: AppColors.text,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  controller.isDarkMode ? 'Light mode' : 'Dark mode',
                  style: const TextStyle(fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'passenger',
          height: 44,
          child: Row(
            children: [
              Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.green),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Open Passenger App',
                  style: TextStyle(fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(height: 8),
        const PopupMenuItem<String>(
          value: 'logout',
          height: 44,
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 18, color: AppColors.red),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.red,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (selected == 'theme') {
      controller.toggleTheme();
    } else if (selected == 'passenger') {
      Get.snackbar('Passenger App', 'Rai Bus passenger app will open here.');
    } else if (selected == 'logout') {
      onLogout();
    }
  }
}
