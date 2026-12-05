// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';
import '../../admin/models/bus_model.dart';
import 'pos_widgets.dart';

class PosSeatSelector extends StatelessWidget {
  const PosSeatSelector({
    super.key,
    required this.controller,
    required this.bus,
  });

  final AdminController controller;
  final BusModel bus;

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
          const Text(
            'Select Active Coach',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: controller.selectedBus,
            isExpanded: true,
            items: controller.buses
                .map(
                  (b) => DropdownMenuItem(
                    value: b.name,
                    child: Text(
                      '${b.name} \u00B7 ${b.route} (${b.departure}) \u00B7 \u09F3${b.fare}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) {
                controller.selectBus(
                  controller.buses.firstWhere((x) => x.name == v),
                );
              }
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surface,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.outlineVariant),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              PosLegendDot(color: AppColors.text, label: 'Available', textColor: AppColors.muted),
              PosLegendDot(color: AppColors.amber, label: 'Selected', textColor: AppColors.amber),
              PosLegendDot(color: AppColors.green, label: 'Booked', textColor: AppColors.green),
            ],
          ),
          const SizedBox(height: 16),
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
          cells.add(Expanded(child: _seatBtn(id)));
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
          lastCells.add(Expanded(child: _seatBtn(id)));
        }
        if (c < totalCols - 1) lastCells.add(const SizedBox(width: 8));
      }
      rowWidgets.add(Row(children: lastCells));
    }

    return Column(children: rowWidgets);
  }

  Widget _seatBtn(int id) {
    final booked = bus.bookedSeatNumbers.contains(id);
    final selected = controller.selectedSeats.contains(id);
    final bg = booked
        ? AppColors.green
        : selected
        ? AppColors.amber
        : AppColors.text;
    final fg = booked
        ? const Color(0xFF052E16)
        : selected
        ? const Color(0xFF2A1700)
        : const Color(0xFF2E3039);

    return InkWell(
      onTap: booked ? null : () => controller.toggleSeat(id),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '$id',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: fg,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
