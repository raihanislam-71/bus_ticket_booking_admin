// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/analytics_data.dart';

class AnalyticsKpiRow extends StatelessWidget {
  const AnalyticsKpiRow({super.key, required this.data});

  final AnalyticsDataset data;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _KpiCard(
        label: 'Total Revenue',
        value: data.revenue,
        badgeText: data.revenueBadge,
        badgeColor: data.revenueBadgePositive
            ? AppColors.green
            : AppColors.burntOrange,
        comparisonText: data.comparisonLabel,
      ),
      _KpiCard(
        label: 'Tickets Booked',
        value: data.tickets,
        badgeText: data.ticketsBadge,
        badgeColor: data.ticketsBadgePositive
            ? AppColors.green
            : AppColors.burntOrange,
        comparisonText: data.comparisonLabel,
      ),
      _KpiCard(
        label: 'Seat Occupancy',
        value: data.occupancy,
        badgeText: data.occupancyBadge,
        badgeColor: data.occupancyBadgePositive
            ? AppColors.green
            : AppColors.burntOrange,
      ),
      _KpiCard(
        label: 'Active Coaches',
        value: data.activeCoaches,
        badgeText: data.ratingBadge,
        badgeColor: AppColors.amber,
        badgeIcon: Icons.star,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        if (w >= 1020) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < cards.length; i++) ...[
                Expanded(child: cards[i]),
                if (i < cards.length - 1) const SizedBox(width: 16),
              ],
            ],
          );
        }
        if (w >= 540) {
          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 16),
                  Expanded(child: cards[1]),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cards[2]),
                  const SizedBox(width: 16),
                  Expanded(child: cards[3]),
                ],
              ),
            ],
          );
        }
        return Column(
          children: [
            for (int i = 0; i < cards.length; i++) ...[
              cards[i],
              if (i < cards.length - 1) const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.badgeText,
    required this.badgeColor,
    this.badgeIcon,
    this.comparisonText,
  });

  final String label;
  final String value;
  final String badgeText;
  final Color badgeColor;
  final IconData? badgeIcon;
  final String? comparisonText;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 142),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.muted,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (badgeIcon != null) ...[
                      Icon(badgeIcon, size: 12, color: badgeColor),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      badgeText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: badgeColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _AnimatedValueText(
            value: value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
              letterSpacing: -0.25,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          if (comparisonText != null) ...[
            const SizedBox(height: 6),
            Text(
              comparisonText!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnimatedValueText extends StatefulWidget {
  const _AnimatedValueText({required this.value, required this.style});

  final String value;
  final TextStyle style;

  @override
  State<_AnimatedValueText> createState() => _AnimatedValueTextState();
}

class _AnimatedValueTextState extends State<_AnimatedValueText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  )..forward();
  String? _prevValue;

  @override
  void didUpdateWidget(covariant _AnimatedValueText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _prevValue = oldWidget.value;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final progress = Curves.easeOutCubic.transform(_controller.value);
        return Text(_formatValue(progress), style: widget.style);
      },
    );
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;

  String _formatValue(double progress) {
    final value = widget.value;
    final prev = _prevValue;
    if (value.contains('%')) {
      final end = double.tryParse(value.replaceAll('%', '').trim()) ?? 0;
      final start = prev != null && prev.contains('%')
          ? (double.tryParse(prev.replaceAll('%', '').trim()) ?? 0)
          : 0.0;
      return '${_lerp(start, end, progress).toStringAsFixed(1)}%';
    }
    if (value.contains('/')) {
      final parts = value.split('/');
      final endL = int.tryParse(parts.first.trim()) ?? 0;
      final endR = int.tryParse(parts.last.trim()) ?? 0;
      final prevParts = prev != null && prev.contains('/') ? prev.split('/') : null;
      final startL = prevParts != null ? (int.tryParse(prevParts.first.trim()) ?? 0) : 0;
      final startR = prevParts != null ? (int.tryParse(prevParts.last.trim()) ?? 0) : 0;
      return '${_lerp(startL.toDouble(), endL.toDouble(), progress).round()} / ${_lerp(startR.toDouble(), endR.toDouble(), progress).round()}';
    }
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    final end = int.tryParse(digits) ?? 0;
    if (end == 0) return value;
    final prevDigits = prev?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
    final start = int.tryParse(prevDigits) ?? 0;
    final current = _lerp(start.toDouble(), end.toDouble(), progress).round();
    final formatted = _formatIndian(current);
    return value.contains('\u09F3') ? '\u09F3$formatted' : formatted;
  }

  String _formatIndian(int number) {
    final digits = number.toString();
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var remaining = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (remaining.length > 2) {
      groups.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) groups.insert(0, remaining);
    return '${groups.join(',')},$lastThree';
  }
}
