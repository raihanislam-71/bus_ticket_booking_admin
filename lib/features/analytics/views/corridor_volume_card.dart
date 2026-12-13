// ignore_for_file: deprecated_member_use
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/analytics_controller.dart';
import '../models/analytics_data.dart';
import 'corridor_bars_painter.dart';

class CorridorVolumeCard extends StatefulWidget {
  const CorridorVolumeCard({super.key});

  @override
  State<CorridorVolumeCard> createState() => _CorridorVolumeCardState();
}

class _CorridorVolumeCardState extends State<CorridorVolumeCard>
    with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();
  late final AnimationController _morphController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );
  List<CorridorVolumeItem> _prevItems = const [];
  List<CorridorVolumeItem> _targetItems = const [];
  String? _lastRange;

  @override
  void dispose() {
    _controller.dispose();
    _morphController.dispose();
    super.dispose();
  }

  List<CorridorVolumeItem> _lerpItems(
    List<CorridorVolumeItem> next,
    String range,
  ) {
    if (_lastRange != null && _lastRange != range) {
      _lastRange = range;
      _prevItems = const [];
      _targetItems = next;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.forward(from: 0);
      });
      return next;
    }
    _lastRange = range;
    if (!listEquals(_targetItems, next)) {
      _prevItems = _targetItems.isEmpty ? next : _targetItems;
      _targetItems = next;
      if (_prevItems != next) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _morphController.forward(from: 0);
        });
      }
    }
    if (!_morphController.isAnimating && _morphController.value == 0) {
      return next;
    }
    final t = Curves.easeOutCubic.transform(_morphController.value);
    final prevByCode = {for (final item in _prevItems) item.code: item};
    return next.map((item) {
      final old = prevByCode[item.code];
      if (old == null) return item;
      int lerpInt(int a, int b) => (a + (b - a) * t).round();
      return CorridorVolumeItem(
        code: item.code,
        ac: lerpInt(old.ac, item.ac),
        sleeper: lerpInt(old.sleeper, item.sleeper),
        nonAc: lerpInt(old.nonAc, item.nonAc),
        counter: lerpInt(old.counter, item.counter),
      );
    }).toList();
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
          SizedBox(
            width: double.infinity,
            child: Wrap(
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
                      'Stacked tickets by coach type across top 10 routes',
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
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 220,
            width: double.infinity,
            child: GetBuilder<AnalyticsController>(
              autoRemove: false,
              builder: (c) {
                final items = c.corridors;
                return AnimatedBuilder(
                  animation: Listenable.merge([_controller, _morphController]),
                  builder: (context, _) => CustomPaint(
                    painter: CorridorBarsPainter(
                      items: _lerpItems(items, c.selectedRange),
                      progress: Curves.easeOutCubic.transform(_controller.value),
                    ),
                  ),
                );
              },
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
