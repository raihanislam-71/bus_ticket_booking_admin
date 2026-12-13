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
          _ChartHeader(selectedRange: controller.selectedRange),
          const SizedBox(height: 18),
          _InteractiveVelocityChart(
            data: controller.current,
            selectedRange: controller.selectedRange,
            hoveredIndex: controller.hoveredIndex,
            onHover: controller.setHoveredIndex,
          ),
        ],
      ),
    );
  }
}

class _ChartHeader extends StatelessWidget {
  const _ChartHeader({required this.selectedRange});

  final String selectedRange;

  String get _subtitle => switch (selectedRange) {
    '1d' => 'Showing revenue trend for today',
    '30d' => 'Showing revenue trend for last 30 days',
    _ => 'Showing revenue trend for last 7 days',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Revenue Velocity',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _InteractiveVelocityChart extends StatefulWidget {
  const _InteractiveVelocityChart({
    required this.data,
    required this.selectedRange,
    required this.hoveredIndex,
    required this.onHover,
  });

  final AnalyticsDataset data;
  final String selectedRange;
  final int? hoveredIndex;
  final ValueChanged<int?> onHover;

  @override
  State<_InteractiveVelocityChart> createState() =>
      _InteractiveVelocityChartState();
}

class _InteractiveVelocityChartState extends State<_InteractiveVelocityChart>
    with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();
  late final AnimationController _morphController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );
  late AnalyticsDataset _prevData = widget.data;

  @override
  void didUpdateWidget(covariant _InteractiveVelocityChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedRange != widget.selectedRange) {
      _prevData = widget.data;
      _controller.forward(from: 0);
    } else if (oldWidget.data != widget.data) {
      _prevData = oldWidget.data;
      _morphController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _morphController.dispose();
    super.dispose();
  }

  AnalyticsDataset _interpolatedData() {
    if (!_morphController.isAnimating && _morphController.value == 0) {
      return widget.data;
    }
    final t = Curves.easeOutCubic.transform(_morphController.value);
    final prev = _prevData.dailyRevenue;
    final next = widget.data.dailyRevenue;
    if (prev.length != next.length) return widget.data;
    final lerped = [
      for (int i = 0; i < next.length; i++)
        (prev[i] + (next[i] - prev[i]) * t).round(),
    ];
    return AnalyticsDataset(
      revenue: widget.data.revenue,
      tickets: widget.data.tickets,
      occupancy: widget.data.occupancy,
      activeCoaches: widget.data.activeCoaches,
      labels: widget.data.labels,
      dailyRevenue: lerped,
      dailyTickets: widget.data.dailyTickets,
      activeIndex: widget.data.activeIndex,
    );
  }

  static const double _leftPad = 56;
  static const double _rightPad = 24;
  static const double _topPad = 24;
  static const double _bottomPad = 42;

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
                    animation: Listenable.merge([_controller, _morphController]),
                    builder: (context, _) => CustomPaint(
                      size: size,
                      painter: VelocityChartPainter(
                        data: _interpolatedData(),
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
                  if (widget.data.labels.isNotEmpty)
                    VelocityChartTooltip(
                      data: widget.data,
                      index: (widget.hoveredIndex ?? widget.data.activeIndex)
                          .clamp(0, widget.data.labels.length - 1),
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
