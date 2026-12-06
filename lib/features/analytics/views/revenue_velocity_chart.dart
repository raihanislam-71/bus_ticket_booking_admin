// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/analytics_controller.dart';
import '../models/analytics_data.dart';
import 'revenue_chart_tooltip.dart';
import 'revenue_velocity_painter.dart';

class RevenueVelocityCard extends StatelessWidget {
  const RevenueVelocityCard({super.key, required this.controller});

  final AnalyticsController controller;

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
          const _ChartHeader(),
          const SizedBox(height: 18),
          _InteractiveVelocityChart(
            data: controller.current,
            hoveredIndex: controller.hoveredIndex,
            onHover: controller.setHoveredIndex,
          ),
        ],
      ),
    );
  }
}

class _ChartHeader extends StatelessWidget {
  const _ChartHeader();

  @override
  Widget build(BuildContext context) {
    return Wrap(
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
              'Revenue & Ticket Velocity',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Hover any point to inspect daily fare collection and seat volume',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => Transform.translate(
                offset: Offset(-18 * (1 - value), 0),
                child: Opacity(opacity: value, child: child),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SeriesLegend(
                    color: AppColors.blue,
                    label: 'Revenue (\u09F3)',
                  ),
                  SizedBox(width: 16),
                  _SeriesLegend(color: AppColors.amber, label: 'Tickets'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SeriesLegend extends StatelessWidget {
  const _SeriesLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 4,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 6),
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

class _InteractiveVelocityChart extends StatefulWidget {
  const _InteractiveVelocityChart({
    required this.data,
    required this.hoveredIndex,
    required this.onHover,
  });

  final AnalyticsDataset data;
  final int? hoveredIndex;
  final ValueChanged<int?> onHover;

  @override
  State<_InteractiveVelocityChart> createState() =>
      _InteractiveVelocityChartState();
}

class _InteractiveVelocityChartState extends State<_InteractiveVelocityChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void didUpdateWidget(covariant _InteractiveVelocityChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static const double _leftPad = 52;
  static const double _rightPad = 18;
  static const double _topPad = 18;
  static const double _bottomPad = 34;

  int _nearestIndex(Offset pos, Size size) {
    final plotW = size.width - _leftPad - _rightPad;
    final count = widget.data.labels.length;
    if (plotW <= 0 || count <= 1) return 0;
    final step = plotW / (count - 1);
    return ((pos.dx - _leftPad) / step).round().clamp(0, count - 1);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 245,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, 245);
          return MouseRegion(
            onHover: (e) =>
                widget.onHover(_nearestIndex(e.localPosition, size)),
            onExit: (_) => widget.onHover(null),
            child: GestureDetector(
              onTapDown: (d) =>
                  widget.onHover(_nearestIndex(d.localPosition, size)),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => CustomPaint(
                      size: size,
                      painter: VelocityChartPainter(
                        data: widget.data,
                        hoveredIndex: widget.hoveredIndex,
                        leftPad: _leftPad,
                        rightPad: _rightPad,
                        topPad: _topPad,
                        bottomPad: _bottomPad,
                        progress: Curves.easeOutCubic.transform(
                          _controller.value,
                        ),
                      ),
                    ),
                  ),
                  if (widget.hoveredIndex != null)
                    VelocityChartTooltip(
                      data: widget.data,
                      index: widget.hoveredIndex!,
                      chartWidth: size.width,
                      leftPad: _leftPad,
                      rightPad: _rightPad,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
