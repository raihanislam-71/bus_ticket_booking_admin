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
    final count = data.labels.length;
    if (plotW <= 0 || plotH <= 0 || count < 2) return;

    final maxRaw = data.dailyRevenue.fold<int>(0, math.max);
    final maxY = _niceMaxY(maxRaw);
    _drawGridAndAxes(canvas, size, plotW, plotH, maxY, count);

    final revPts = <Offset>[];
    for (int i = 0; i < count; i++) {
      final x = leftPad + (i * plotW) / (count - 1);
      final ratio = (data.dailyRevenue[i] / maxY).clamp(0.0, 1.0);
      revPts.add(Offset(x, topPad + plotH * (1 - ratio)));
    }

    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(leftPad - 10, topPad - 10, (plotW + 20) * progress, plotH + 20),
    );
    final animatedPts = _risePoints(revPts, topPad + plotH, progress);
    _drawAreaAndCurve(canvas, animatedPts, topPad + plotH);
    _drawDots(canvas, animatedPts);
    canvas.restore();

    _drawXLabels(canvas, revPts, topPad + plotH + 10);
  }

  double _niceMaxY(int maxVal) {
    if (maxVal <= 100000) return 100000;
    final padded = maxVal * 1.15;
    final exp = (math.log(padded) / math.ln10).floor();
    final pow10 = math.pow(10, exp).toDouble();
    final frac = padded / pow10;
    final nice = frac <= 1.2 ? 1.2 : (frac <= 2 ? 2.0 : (frac <= 5 ? 5.0 : 10.0));
    return nice * pow10;
  }

  String _formatYLabel(double value) {
    if (value <= 0) return '\u09F30';
    if (value >= 10000000) {
      final cr = value / 10000000;
      return cr == cr.roundToDouble()
          ? '\u09F3${cr.toInt()}Cr'
          : '\u09F3${cr.toStringAsFixed(1)}Cr';
    }
    if (value >= 100000) {
      final l = value / 100000;
      return l == l.roundToDouble()
          ? '\u09F3${l.toInt()}L'
          : '\u09F3${l.toStringAsFixed(1)}L';
    }
    if (value >= 1000) {
      final k = value / 1000;
      return k == k.roundToDouble()
          ? '\u09F3${k.toInt()}K'
          : '\u09F3${k.toStringAsFixed(1)}K';
    }
    return '\u09F3${value.round()}';
  }

  List<Offset> _risePoints(List<Offset> points, double baseY, double p) {
    final rise = 1 - p;
    return points
        .map((pt) => Offset(pt.dx, baseY - (baseY - pt.dy) * (1 - rise * 0.55)))
        .toList();
  }

  void _drawGridAndAxes(
    Canvas canvas,
    Size size,
    double plotW,
    double plotH,
    double maxY,
    int count,
  ) {
    final gridPaint = Paint()
      ..color = AppColors.outlineVariant.withValues(alpha: 0.25)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final ratio = i / 4;
      final y = topPad + plotH * (1 - ratio);
      canvas.drawLine(Offset(leftPad, y), Offset(size.width - rightPad, y), gridPaint);
      final tp = TextPainter(
        text: TextSpan(
          text: _formatYLabel(maxY * ratio),
          style: const TextStyle(fontSize: 11, color: AppColors.outline),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 10, y - tp.height / 2));
    }

    for (int i = 0; i < count; i++) {
      final x = leftPad + (i * plotW) / (count - 1);
      canvas.drawLine(Offset(x, topPad), Offset(x, topPad + plotH), gridPaint);
    }
  }

  void _drawAreaAndCurve(Canvas canvas, List<Offset> pts, double baseY) {
    final curvePath = _smoothPath(pts, baseY);
    final areaPath = Path.from(curvePath)
      ..lineTo(pts.last.dx, baseY)
      ..lineTo(pts.first.dx, baseY)
      ..close();

    canvas.drawPath(
      areaPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.cyan.withValues(alpha: 0.35),
            AppColors.blue.withValues(alpha: 0.14),
            AppColors.blue.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTRB(leftPad, topPad, pts.last.dx, baseY)),
    );
    canvas.drawPath(
      curvePath,
      Paint()
        ..color = AppColors.cyan
        ..strokeWidth = 2.8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  Path _smoothPath(List<Offset> pts, double baseY) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 0; i < pts.length - 1; i++) {
      final p0 = pts[i];
      final p1 = pts[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(
        midX,
        p0.dy.clamp(topPad, baseY),
        midX,
        p1.dy.clamp(topPad, baseY),
        p1.dx,
        p1.dy.clamp(topPad, baseY),
      );
    }
    return path;
  }

  void _drawDots(Canvas canvas, List<Offset> pts) {
    final activeIdx = (hoveredIndex ?? data.activeIndex).clamp(0, pts.length - 1);
    for (int i = 0; i < pts.length; i++) {
      final isActive = i == activeIdx;
      final c = pts[i];
      canvas.drawCircle(
        c,
        isActive ? 10 : 7,
        Paint()
          ..color = AppColors.cyan.withValues(alpha: isActive ? 0.45 : 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawCircle(
        c,
        isActive ? 5.5 : 4.0,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        c,
        isActive ? 5.5 : 4.0,
        Paint()
          ..color = AppColors.cyan
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _drawXLabels(Canvas canvas, List<Offset> pts, double labelY) {
    final activeIdx = (hoveredIndex ?? data.activeIndex).clamp(0, pts.length - 1);
    for (int i = 0; i < data.labels.length; i++) {
      final isActive = i == activeIdx;
      final tp = TextPainter(
        textAlign: TextAlign.center,
        text: TextSpan(
          text: data.labels[i],
          style: TextStyle(
            fontSize: 11,
            height: 1.25,
            color: isActive ? AppColors.text : AppColors.muted,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pts[i].dx - tp.width / 2, labelY));
    }
  }

  @override
  bool shouldRepaint(covariant VelocityChartPainter old) =>
      old.data != data ||
      old.hoveredIndex != hoveredIndex ||
      old.progress != progress;
}
