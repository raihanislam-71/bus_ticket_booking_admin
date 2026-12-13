// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/analytics_controller.dart';
import '../models/analytics_data.dart';

class CoachUtilizationCard extends StatefulWidget {
  const CoachUtilizationCard({super.key});

  @override
  State<CoachUtilizationCard> createState() => _CoachUtilizationCardState();
}

class _CoachUtilizationCardState extends State<CoachUtilizationCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();
  String? _lastRange;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GetBuilder<AnalyticsController>(
    id: 'coach_utilization',
    autoRemove: false,
    builder: (c) {
      if (_lastRange != null && _lastRange != c.selectedRange) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _controller.forward(from: 0);
        });
      }
      _lastRange = c.selectedRange;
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
                _UtilizationBar(
                  item: items[i],
                  animation: _controller,
                ),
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
  const _UtilizationBar({required this.item, required this.animation});

  final CoachUtilizationItem item;
  final Animation<double> animation;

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
                child: AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) {
                    final progress = Curves.easeOutCubic.transform(
                      animation.value,
                    );
                    return FractionallySizedBox(
                      widthFactor: (item.percent / 100) * progress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: item.color,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    );
                  },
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
