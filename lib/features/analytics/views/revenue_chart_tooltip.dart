// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/analytics_data.dart';

class VelocityChartTooltip extends StatelessWidget {
  const VelocityChartTooltip({
    super.key,
    required this.data,
    required this.index,
    required this.chartWidth,
    required this.leftPad,
    required this.rightPad,
  });

  final AnalyticsDataset data;
  final int index;
  final double chartWidth;
  final double leftPad;
  final double rightPad;

  String _formatAmount(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return s;
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    return '${parts.join(',')},$last3';
  }

  @override
  Widget build(BuildContext context) {
    final plotW = chartWidth - leftPad - rightPad;
    final x = leftPad + (index * plotW) / (data.labels.length - 1);
    final left = math.min(math.max(x - 56, leftPad), chartWidth - 150);

    final label = data.labels[index].replaceAll('\n', ' ');

    return Positioned(
      left: left,
      top: 4,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.outlineVariant),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '\u09F3${_formatAmount(data.dailyRevenue[index])}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$label \u00B7 ${data.dailyTickets[index]} tickets',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.muted,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
