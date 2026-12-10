// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/models/bus_model.dart';
import 'fleet_seat_map_details.dart';

class FleetSeatMap extends StatelessWidget {
  const FleetSeatMap({
    super.key,
    required this.bus,
    required this.selectedSeats,
    required this.onSelectSeat,
  });

  final BusModel bus;
  final Set<int> selectedSeats;
  final ValueChanged<int> onSelectSeat;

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
          FleetSeatMapDetails(bus: bus),
          const SizedBox(height: 14),
          const FleetSeatLegend(),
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
    const gap = 8.0;
    final seatHeight = cols == 3 ? 28.0 : 36.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final slotWidth = (constraints.maxWidth - 4 * gap) / 5;
        int seatId = 1;
        final rowWidgets = <Widget>[];

        Widget buildRow(List<Widget> cells) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: cells,
        );

        for (int r = 0; r < rows; r++) {
          final cells = <Widget>[];
          for (int c = 0; c < totalCols; c++) {
            if (c == aisleIdx || seatId > mainSeats) {
              cells.add(SizedBox(width: slotWidth, height: seatHeight));
            } else {
              final id = seatId++;
              cells.add(
                SizedBox(
                  width: slotWidth,
                  child: _seatButton(id, height: seatHeight),
                ),
              );
            }
            if (c < totalCols - 1) cells.add(const SizedBox(width: gap));
          }
          rowWidgets.add(buildRow(cells));
          rowWidgets.add(const SizedBox(height: gap));
        }

        if (seatId <= bus.seats) {
          final lastCells = <Widget>[];
          final fillAisle = lastRow == totalCols;
          for (int c = 0; c < totalCols; c++) {
            if ((!fillAisle && c == aisleIdx) || seatId > bus.seats) {
              lastCells.add(SizedBox(width: slotWidth, height: seatHeight));
            } else {
              final id = seatId++;
              lastCells.add(
                SizedBox(
                  width: slotWidth,
                  child: _seatButton(id, height: seatHeight),
                ),
              );
            }
            if (c < totalCols - 1) lastCells.add(const SizedBox(width: gap));
          }
          rowWidgets.add(buildRow(lastCells));
        }

        return Column(children: rowWidgets);
      },
    );
  }

  Widget _seatButton(int id, {double height = 36}) {
    final isBooked = bus.bookedSeatNumbers.contains(id);
    final isSelected = selectedSeats.contains(id);
    return InkWell(
      onTap: isBooked ? null : () => onSelectSeat(id),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isBooked
              ? AppColors.green
              : isSelected
              ? AppColors.amber
              : AppColors.text,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '$id',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isBooked
                ? const Color(0xFF052E16)
                : isSelected
                ? const Color(0xFF2A1700)
                : const Color(0xFF2E3039),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
