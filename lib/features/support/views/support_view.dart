// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/support_controller.dart';
import 'counter_support_card.dart';

class SupportView extends StatelessWidget {
  const SupportView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<SupportController>()) {
      Get.put(SupportController()).startSync();
    }
    return GetBuilder<SupportController>(
      autoRemove: false,
      builder: (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Counter Support Directory',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Active counter support contacts synced with Firebase for the passenger app.',
            style: TextStyle(fontSize: 14, color: AppColors.muted),
          ),
          const SizedBox(height: 22),
          if (c.cards.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: const Text(
                'No active counter support cards available yet.',
                style: TextStyle(fontSize: 14, color: AppColors.muted),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 860) {
                  return Column(
                    children: [
                      for (int i = 0; i < c.cards.length; i++) ...[
                        CounterSupportCard(card: c.cards[i]),
                        if (i < c.cards.length - 1) const SizedBox(height: 16),
                      ],
                    ],
                  );
                }
                return Column(
                  children: [
                    for (int i = 0; i < c.cards.length; i += 2) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: CounterSupportCard(card: c.cards[i])),
                          const SizedBox(width: 16),
                          Expanded(
                            child: i + 1 < c.cards.length
                                ? CounterSupportCard(card: c.cards[i + 1])
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                      if (i + 2 < c.cards.length) const SizedBox(height: 16),
                    ],
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
