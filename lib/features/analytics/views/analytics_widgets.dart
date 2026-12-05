// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/admin_widgets.dart';

class AnalyticsMetric extends StatelessWidget {
  const AnalyticsMetric(
    this.label,
    this.value,
    this.delta,
    this.icon,
    this.color, {
    super.key,
  });
  final String label, value, delta;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Icon(icon, color: color),
        Text(
          label,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(delta, style: TextStyle(color: color, fontSize: 11)),
          ],
        ),
      ],
    ),
  );
}

class AnalyticsBars extends StatelessWidget {
  const AnalyticsBars({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 150,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(
        7,
        (i) => Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  width: 14,
                  height: 40.0 + i * 13,
                  decoration: BoxDecoration(
                    color: AppColors.blue,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 9,
                  height: 24.0 + i * 9,
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              ['M', 'T', 'W', 'T', 'F', 'S', 'S'][i],
              style: const TextStyle(fontSize: 10, color: AppColors.muted),
            ),
          ],
        ),
      ),
    ),
  );
}

class AnalyticsLegend extends StatelessWidget {
  const AnalyticsLegend({super.key, required this.color, required this.text});
  final Color color;
  final String text;
  @override
  Widget build(BuildContext c) => Row(
    children: [
      CircleAvatar(radius: 4, backgroundColor: color),
      const SizedBox(width: 5),
      Text(text, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
    ],
  );
}

class AnalyticsShare extends StatelessWidget {
  const AnalyticsShare(
    this.name,
    this.amount,
    this.percent,
    this.value,
    this.color, {
    super.key,
  });
  final String name, amount, percent;
  final double value;
  final Color color;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(name)),
            Text(amount, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(width: 8),
            Text(percent, style: const TextStyle(color: AppColors.muted)),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: value,
          color: color,
          backgroundColor: AppColors.raised,
          minHeight: 5,
        ),
      ],
    ),
  );
}

class AnalyticsRouteLine extends StatelessWidget {
  const AnalyticsRouteLine(this.name, this.value, this.count, {super.key});
  final String name, count;
  final double value;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Expanded(flex: 3, child: Text(name)),
        Expanded(
          flex: 4,
          child: LinearProgressIndicator(
            value: value / 100,
            color: AppColors.blue,
            backgroundColor: AppColors.raised,
            minHeight: 6,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          count,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    ),
  );
}
