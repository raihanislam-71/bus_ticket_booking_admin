// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/notices_controller.dart';
import 'create_notice_dialog.dart';
import 'notice_item_card.dart';

class NoticesView extends StatelessWidget {
  const NoticesView({super.key});

  Future<void> _openCreateDialog(
    BuildContext context,
    NoticesController controller,
  ) async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => CreateNoticeDialog(controller: controller),
    );
    if (created == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Notice published to Firebase & queued for push delivery.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<NoticesController>()) {
      Get.put(NoticesController());
    }
    final controller = Get.find<NoticesController>();
    return GetBuilder<NoticesController>(
      id: 'notices_list',
      autoRemove: false,
      builder: (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _NoticesHeader(onCreate: () => _openCreateDialog(context, c)),
          const SizedBox(height: 22),
          if (c.isLoading) const LinearProgressIndicator(minHeight: 2),
          if (!c.isLoading && c.notices.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.campaign_outlined,
                    size: 36,
                    color: AppColors.muted,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No notices published yet.',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tap "Create Notice" to send an in-app and Firebase push notification to all users.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          for (int i = 0; i < c.notices.length; i++) ...[
            NoticeItemCard(
              notice: c.notices[i],
              onDelete: () => controller.deleteNotice(c.notices[i]),
            ),
            if (i < c.notices.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _NoticesHeader extends StatelessWidget {
  const _NoticesHeader({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton.icon(
      onPressed: onCreate,
      icon: const Icon(Icons.add, size: 18),
      label: const Text('Create Notice'),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.blue,
        foregroundColor: AppColors.text,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        const title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notices & Push Alerts',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Publish in-app notices and Firebase push notifications for mobile & web users.',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ],
        );

        if (constraints.maxWidth < 700) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, const SizedBox(height: 12), button],
          );
        }
        return Row(
          children: [
            const Expanded(child: title),
            const SizedBox(width: 12),
            button,
          ],
        );
      },
    );
  }
}
