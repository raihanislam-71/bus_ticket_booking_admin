// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/analytics_data.dart';

class CorridorBarsPainter extends CustomPainter {
  CorridorBarsPainter({required this.items, this.progress = 1});

  final List<CorridorVolumeItem> items;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 42.0;
    const rightPad = 14.0;
    const topPad = 24.0;
    const bottomPad = 32.0;
    final plotW = size.width - leftPad - rightPad;
    final plotH = size.height - topPad - bottomPad;
    if (plotW <= 0 || plotH <= 0) return;

    final highest = items.isEmpty
        ? 0
        : items.map((e) => e.total).reduce(math.max);
    final maxVal = highest <= 20
        ? 20
        : highest <= 50
        ? 50
        : highest <= 100
        ? 100
        : highest <= 250
        ? 250
        : ((highest / 100).ceil() * 100);

    final baseY = topPad + plotH;
    _drawGrid(canvas, size, leftPad, rightPad, plotH, baseY, maxVal);
    if (items.isEmpty) return;

    final slotCount = math.max(5, items.length);
    final slotW = plotW / slotCount;
    final barW = math.min(58.0, slotW * 0.58);

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final cx = leftPad + slotW * (i + 0.5);
      final left = cx - barW / 2;
      final segments = [
        (item.ac, AppColors.blue),
        (item.sleeper, AppColors.green),
        (item.nonAc, AppColors.amber),
      ];

      double currentBottom = baseY;
      for (final seg in segments) {
        final segH = (seg.$1 / maxVal) * plotH * progress;
        canvas.drawRect(
          Rect.fromLTWH(left, currentBottom - segH, barW, segH),
          Paint()..color = seg.$2,
        );
        currentBottom -= segH;
      }

      _paintText(
        canvas,
        '${item.total}',
        Offset(cx, currentBottom - 16),
        const TextStyle(
          fontSize: 11,
          color: AppColors.text,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      );
      _paintText(
        canvas,
        item.code,
        Offset(cx, baseY + 14),
        TextStyle(
          fontSize: items.length > 7 ? 10 : 11,
          color: AppColors.muted,
        ),
        maxWidth: slotW - 4,
      );
    }
  }

  void _drawGrid(
    Canvas canvas,
    Size size,
    double leftPad,
    double rightPad,
    double plotH,
    double baseY,
    int maxVal,
  ) {
    final step = maxVal ~/ 4;
    final ticks = [maxVal, step * 3, step * 2, step, 0];
    final dashPaint = Paint()
      ..color = AppColors.outlineVariant.withValues(alpha: 0.4)
      ..strokeWidth = 1;

    for (final t in ticks) {
      final y = baseY - (t / maxVal) * plotH;
      if (t == 0) {
        canvas.drawLine(
          Offset(leftPad, y),
          Offset(size.width - rightPad, y),
          Paint()
            ..color = AppColors.outline.withValues(alpha: 0.6)
            ..strokeWidth = 1,
        );
      } else {
        double x = leftPad;
        while (x < size.width - rightPad) {
          canvas.drawLine(
            Offset(x, y),
            Offset(math.min(x + 3, size.width - rightPad), y),
            dashPaint,
          );
          x += 7;
        }
      }

      final tp = TextPainter(
        text: TextSpan(
          text: '$t',
          style: const TextStyle(fontSize: 11, color: AppColors.outline),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 8, y - tp.height / 2));
    }
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset center,
    TextStyle style, {
    double? maxWidth,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: maxWidth != null ? '\u2026' : null,
    )..layout(maxWidth: maxWidth ?? double.infinity);
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CorridorBarsPainter old) =>
      old.progress != progress || old.items != items;
}
