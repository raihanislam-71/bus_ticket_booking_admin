// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class AddBusSeatPreview extends StatelessWidget {
  const AddBusSeatPreview({
    super.key,
    required this.seats,
    required this.columns,
    required this.lastRowSeats,
  });

  final int seats;
  final int columns;
  final int lastRowSeats;

  @override
  Widget build(BuildContext context) {
    final effectiveCols = columns == 3 ? 3 : 4;
    final effectiveLast = effectiveCols == 3
        ? lastRowSeats.clamp(3, 4)
        : lastRowSeats.clamp(4, 5);

    if (seats <= 0 || columns == 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: const Column(
          children: [
            Icon(Icons.event_seat_outlined, size: 32, color: AppColors.muted),
            SizedBox(height: 10),
            Text(
              'Select Columns & Seats in Section 3 to preview live seat layout',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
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
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(
                  '$seats Seats · $effectiveCols Col · $effectiveLast Rear',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MiniLegend(color: AppColors.green, label: 'Sample'),
                    SizedBox(width: 10),
                    _MiniLegend(color: AppColors.text, label: 'Available'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _buildGrid(effectiveCols, effectiveLast),
        ],
      ),
    );
  }

  Widget _buildGrid(int cols, int lastRow) {
    final mainSeats = math.max(0, seats - lastRow);
    final rows = (mainSeats / cols).ceil();
    final totalCols = cols == 3 ? 4 : 5;
    final aisleIdx = cols == 3 ? 1 : 2;
    const gap = 6.0;
    final seatHeight = cols == 3 ? 24.0 : 30.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final slotWidth = (constraints.maxWidth - 4 * gap) / 5;
        int seatId = 1;
        final rowWidgets = <Widget>[];

        for (int r = 0; r < rows; r++) {
          final cells = <Widget>[];
          for (int c = 0; c < totalCols; c++) {
            if (c == aisleIdx || seatId > mainSeats) {
              cells.add(SizedBox(width: slotWidth, height: seatHeight));
            } else {
              cells.add(
                SizedBox(
                  width: slotWidth,
                  child: _seatTile(seatId++, height: seatHeight),
                ),
              );
            }
            if (c < totalCols - 1) cells.add(const SizedBox(width: gap));
          }
          rowWidgets.add(
            Row(mainAxisAlignment: MainAxisAlignment.center, children: cells),
          );
          rowWidgets.add(const SizedBox(height: gap));
        }

        if (seatId <= seats) {
          final lastCells = <Widget>[];
          final fillAisle = lastRow == totalCols;
          for (int c = 0; c < totalCols; c++) {
            if ((!fillAisle && c == aisleIdx) || seatId > seats) {
              lastCells.add(SizedBox(width: slotWidth, height: seatHeight));
            } else {
              lastCells.add(
                SizedBox(
                  width: slotWidth,
                  child: _seatTile(seatId++, height: seatHeight),
                ),
              );
            }
            if (c < totalCols - 1) lastCells.add(const SizedBox(width: gap));
          }
          rowWidgets.add(
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: lastCells,
            ),
          );
        }

        return Column(children: rowWidgets);
      },
    );
  }

  Widget _seatTile(int id, {double height = 30}) {
    return Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.text,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        '$id',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.surface,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _MiniLegend extends StatelessWidget {
  const _MiniLegend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
    ],
  );
}

class PreviewModeButton extends StatelessWidget {
  const PreviewModeButton({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(999),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: active ? AppColors.blue : AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: active ? null : Border.all(color: AppColors.outlineVariant),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: active ? AppColors.text : AppColors.muted,
        ),
      ),
    ),
  );
}
