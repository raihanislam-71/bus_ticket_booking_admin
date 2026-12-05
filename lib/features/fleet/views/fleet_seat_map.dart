// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/models/bus_model.dart';

class FleetSeatMap extends StatelessWidget {
  const FleetSeatMap({
    super.key,
    required this.bus,
    required this.onToggleSeat,
  });

  final BusModel bus;
  final ValueChanged<int> onToggleSeat;

  @override
  Widget build(BuildContext context) {
    final bookedCount = bus.bookedSeatNumbers.length;
    final emptyCount = math.max(0, bus.seats - bookedCount);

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
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${bus.name} \u00B7 Seats',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$emptyCount Empty \u00B7 $bookedCount Booked',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${bus.seats} Seats',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.amber,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _SeatLegend(color: AppColors.text, label: 'Empty (Available)'),
              _SeatLegend(color: AppColors.green, label: 'Booked'),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: _buildGrid(),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    final cols = bus.effectiveColumns;
    final lastRow = bus.effectiveLastRowSeats;
    final mainSeats = math.max(0, bus.seats - lastRow);
    final rows = (mainSeats / cols).ceil();
    final totalCols = cols == 3 ? 4 : 5;
    final aisleIdx = cols == 3 ? 1 : 2;

    int seatId = 1;
    final rowWidgets = <Widget>[];

    for (int r = 0; r < rows; r++) {
      final cells = <Widget>[];
      for (int c = 0; c < totalCols; c++) {
        if (c == aisleIdx || seatId > mainSeats) {
          cells.add(const Expanded(child: SizedBox(height: 36)));
        } else {
          final id = seatId++;
          cells.add(Expanded(child: _seatButton(id)));
        }
        if (c < totalCols - 1) cells.add(const SizedBox(width: 8));
      }
      rowWidgets.add(Row(children: cells));
      rowWidgets.add(const SizedBox(height: 8));
    }

    if (seatId <= bus.seats) {
      final lastCells = <Widget>[];
      final fillAisle = lastRow == totalCols;
      for (int c = 0; c < totalCols; c++) {
        if ((!fillAisle && c == aisleIdx) || seatId > bus.seats) {
          lastCells.add(const Expanded(child: SizedBox(height: 36)));
        } else {
          final id = seatId++;
          lastCells.add(Expanded(child: _seatButton(id)));
        }
        if (c < totalCols - 1) lastCells.add(const SizedBox(width: 8));
      }
      rowWidgets.add(Row(children: lastCells));
    }

    return Column(children: rowWidgets);
  }

  Widget _seatButton(int id) {
    final isBooked = bus.bookedSeatNumbers.contains(id);
    return InkWell(
      onTap: () => onToggleSeat(id),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isBooked ? AppColors.green : AppColors.text,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '$id',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isBooked ? const Color(0xFF052E16) : const Color(0xFF2E3039),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

class _SeatLegend extends StatelessWidget {
  const _SeatLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color == AppColors.green ? AppColors.green : AppColors.muted,
          ),
        ),
      ],
    );
  }
}
