// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/analytics_controller.dart';
import 'corridor_bars_painter.dart';

class CorridorVolumeCard extends StatefulWidget {
  const CorridorVolumeCard({super.key});

  @override
  State<CorridorVolumeCard> createState() => _CorridorVolumeCardState();
}

class _CorridorVolumeCardState extends State<CorridorVolumeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runAlignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Corridor Booking Volume',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Stacked tickets by coach tier & counter across routes',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: const [
                  _TierLegend(color: AppColors.blue, label: 'AC'),
                  _TierLegend(color: AppColors.green, label: 'Sleeper'),
                  _TierLegend(color: AppColors.amber, label: 'Non-AC'),
                  _TierLegend(color: AppColors.burntOrange, label: 'Counter'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 220,
            width: double.infinity,
            child: GetBuilder<AnalyticsController>(
              builder: (c) => AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: CorridorBarsPainter(
                    items: c.corridors,
                    progress: Curves.easeOutCubic.transform(_controller.value),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TierLegend extends StatelessWidget {
  const _TierLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}
