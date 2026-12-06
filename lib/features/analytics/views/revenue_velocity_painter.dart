// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/analytics_data.dart';

class VelocityChartPainter extends CustomPainter {
  VelocityChartPainter({
    required this.data,
    required this.hoveredIndex,
    required this.leftPad,
    required this.rightPad,
    required this.topPad,
    required this.bottomPad,
    this.progress = 1,
  });

  final AnalyticsDataset data;
  final int? hoveredIndex;
  final double leftPad, rightPad, topPad, bottomPad;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = size.width - leftPad - rightPad;
    final plotH = size.height - topPad - bottomPad;
    if (plotW <= 0 || plotH <= 0) return;

    _drawGridAndYAxis(canvas, size, plotH);
    final count = data.labels.length;
    final revPts = <Offset>[];
    final tktPts = <Offset>[];
    for (int i = 0; i < count; i++) {
      final x = leftPad + (i * plotW) / (count - 1);
      revPts.add(
        Offset(x, topPad + plotH * (1 - data.dailyRevenue[i] / 100000)),
      );
      tktPts.add(Offset(x, topPad + plotH * (1 - data.dailyTickets[i] / 135)));
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(leftPad, topPad, plotW * progress, plotH));
    final animatedRevPts = _risePoints(revPts, topPad + plotH, progress);
    final animatedTktPts = _risePoints(tktPts, topPad + plotH, progress);
    _drawAreaAndLines(canvas, animatedRevPts, animatedTktPts, topPad + plotH);
    _drawPointsAndXLabels(
      canvas,
      animatedRevPts,
      animatedTktPts,
      size.height - 16,
    );
    canvas.restore();
    if (hoveredIndex != null) {
      final x = revPts[hoveredIndex!].dx;
      _drawDashedLine(
        canvas,
        Offset(x, topPad),
        Offset(x, topPad + plotH),
        Paint()
          ..color = AppColors.outline.withValues(alpha: 0.7)
          ..strokeWidth = 1,
      );
    }
  }

  List<Offset> _risePoints(List<Offset> points, double baseY, double progress) {
    final rise = 1 - progress;
    return points
        .map(
          (point) =>
              Offset(point.dx, baseY - (baseY - point.dy) * (1 - rise * 0.55)),
        )
        .toList();
  }

  void _drawGridAndYAxis(Canvas canvas, Size size, double plotH) {
    const labels = ['\u09F3100k', '\u09F375k', '\u09F350k', '\u09F325k'];
    final gridPaint = Paint()
      ..color = AppColors.outlineVariant.withValues(alpha: 0.45)
      ..strokeWidth = 1;

    for (int i = 0; i < labels.length; i++) {
      final y = topPad + (plotH * i / 3.4);
      _drawDashedLine(
        canvas,
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(fontSize: 11, color: AppColors.outline),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 8, y - tp.height / 2));
    }
  }

  void _drawAreaAndLines(
    Canvas canvas,
    List<Offset> revPts,
    List<Offset> tktPts,
    double baseY,
  ) {
    final revPath = Path()..moveTo(revPts.first.dx, revPts.first.dy);
    for (final p in revPts.skip(1)) {
      revPath.lineTo(p.dx, p.dy);
    }
    final areaPath = Path.from(revPath)
      ..lineTo(revPts.last.dx, baseY)
      ..lineTo(revPts.first.dx, baseY)
      ..close();

    canvas.drawPath(
      areaPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.blue.withValues(alpha: 0.34),
            AppColors.blue.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTRB(leftPad, topPad, revPts.last.dx, baseY)),
    );
    canvas.drawPath(
      revPath,
      Paint()
        ..color = AppColors.blue
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final tktPath = Path()..moveTo(tktPts.first.dx, tktPts.first.dy);
    for (final p in tktPts.skip(1)) {
      tktPath.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      tktPath,
      Paint()
        ..color = AppColors.amber
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _drawPointsAndXLabels(
    Canvas canvas,
    List<Offset> revPts,
    List<Offset> tktPts,
    double labelY,
  ) {
    for (int i = 0; i < data.labels.length; i++) {
      final isHovered = hoveredIndex == i;
      _paintDot(
        canvas,
        tktPts[i],
        isHovered ? 6.0 : 4.5,
        AppColors.amber,
        AppColors.card,
      );
      _paintDot(
        canvas,
        revPts[i],
        isHovered ? 7.5 : 6.0,
        AppColors.blue,
        AppColors.text,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: data.labels[i],
          style: TextStyle(
            fontSize: 12,
            color: isHovered ? AppColors.text : AppColors.outline,
            fontWeight: isHovered ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(revPts[i].dx - tp.width / 2, labelY));
    }
  }

  void _paintDot(Canvas canvas, Offset c, double r, Color fill, Color stroke) {
    canvas.drawCircle(c, r, Paint()..color = fill);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dash = 4.0, gap = 4.0;
    final dx = end.dx - start.dx, dy = end.dy - start.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist == 0) return;
    final ux = dx / dist, uy = dy / dist;
    double d = 0;
    while (d < dist) {
      final next = math.min(d + dash, dist);
      canvas.drawLine(
        Offset(start.dx + ux * d, start.dy + uy * d),
        Offset(start.dx + ux * next, start.dy + uy * next),
        paint,
      );
      d += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant VelocityChartPainter old) =>
      old.data != data ||
      old.hoveredIndex != hoveredIndex ||
      old.progress != progress;
}
