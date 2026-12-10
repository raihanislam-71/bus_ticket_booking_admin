// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/analytics_controller.dart';
import '../models/analytics_data.dart';

class PaymentChannelsCard extends StatefulWidget {
  const PaymentChannelsCard({super.key});

  @override
  State<PaymentChannelsCard> createState() => _PaymentChannelsCardState();
}

class _PaymentChannelsCardState extends State<PaymentChannelsCard>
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
  Widget build(BuildContext context) => GetBuilder<AnalyticsController>(
    autoRemove: false,
    builder: (c) {
      final channels = c.paymentChannels;
      return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payment Channels',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Settlement split by mobile wallet, card & cash',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Center(
            child: SizedBox(
              width: 188,
              height: 188,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => CustomPaint(
                      size: const Size(188, 188),
                      painter: _DonutPainter(
                        channels: channels,
                        progress: Curves.easeOutCubic.transform(
                          _controller.value,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Top Wallet',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      SizedBox(
                        width: 118,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            channels.isEmpty
                                ? 'No Data'
                                : '${channels.first.name} ${channels.first.percent}%',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Column(
            children: [
              for (int i = 0; i < channels.length; i += 2) ...[
                Row(
                  children: [
                    Expanded(child: _LegendPill(item: channels[i])),
                    const SizedBox(width: 8),
                    Expanded(
                      child: i + 1 < channels.length
                          ? _LegendPill(item: channels[i + 1])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
                if (i + 2 < channels.length) const SizedBox(height: 8),
              ],
            ],
          ),
        ],
      ),
    );
    },
  );
}

class _LegendPill extends StatelessWidget {
  const _LegendPill({required this.item});

  final PaymentChannelItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: item.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              item.name,
              style: const TextStyle(fontSize: 12, color: AppColors.text),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${item.percent}%',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.muted,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.channels, this.progress = 1});

  final List<PaymentChannelItem> channels;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 24) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = AppColors.raised
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20;
    canvas.drawCircle(center, radius, trackPaint);

    double startAngle = -math.pi / 2;
    final endAngle = -math.pi / 2 + (2 * math.pi * progress);
    const gap = 0.035;
    for (final ch in channels) {
      final sweep = (ch.percent / 100) * 2 * math.pi;
      final visibleSweep = math.max(
        0.0,
        math.min(sweep - gap, endAngle - startAngle),
      );
      if (visibleSweep <= 0) break;
      final paint = Paint()
        ..color = ch.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        rect,
        startAngle,
        math.max(0.01, visibleSweep),
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => old.progress != progress;
}
