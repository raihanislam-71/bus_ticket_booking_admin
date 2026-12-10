// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/analytics_controller.dart';
import '../models/analytics_data.dart';

class CoachUtilizationCard extends StatelessWidget {
  const CoachUtilizationCard({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<AnalyticsController>(
    id: 'coach_utilization',
    autoRemove: false,
    builder: (c) {
      final items = c.utilization;
      return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Coach Class Utilization',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Average seat load factor across active fleet tiers',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Column(
            children: [
              if (items.isEmpty)
                const Text('No upcoming departures today.', style: TextStyle(fontSize: 12, color: AppColors.muted)),
              for (int i = 0; i < items.length; i++) ...[
                _UtilizationBar(item: items[i]),
                if (i < items.length - 1) const SizedBox(height: 4),
              ],
            ],
          ),
        ],
      ),
    );
    },
  );
}

class _UtilizationBar extends StatelessWidget {
  const _UtilizationBar({required this.item});

  final CoachUtilizationItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.route.isEmpty ? 'Route not available' : item.route,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              item.remainingTime.isEmpty
                  ? (item.duration.isEmpty ? 'Time N/A' : item.duration)
                  : item.remainingTime,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.muted,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 10,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.centerLeft,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: item.percent / 100),
                  duration: const Duration(milliseconds: 850),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) => FractionallySizedBox(
                    widthFactor: value,
                    child: Container(
                      decoration: BoxDecoration(
                        color: item.color,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${item.percent}%',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: item.color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
