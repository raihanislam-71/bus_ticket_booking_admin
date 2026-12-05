// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';
import 'fleet_bus_card.dart';
import 'fleet_seat_map.dart';

class FleetView extends StatelessWidget {
  const FleetView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminController>(
      builder: (c) {
        final filtered = c.buses
            .where((b) => b.name.toLowerCase().contains(c.search))
            .toList();
        final activeBus = c.buses.firstWhere(
          (b) => b.name == c.selectedBus,
          orElse: () => c.buses.first,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _FleetHeader(onAddBus: () => c.go('addbus')),
            const SizedBox(height: 22),
            LayoutBuilder(
              builder: (context, constraints) {
                final cards = Column(
                  children: [
                    for (final bus in filtered)
                      FleetBusCard(
                        bus: bus,
                        active: c.selectedBus == bus.name,
                        onTap: () => c.selectBus(bus),
                      ),
                  ],
                );
                final seatMap = FleetSeatMap(
                  bus: activeBus,
                  onToggleSeat: (seat) => c.toggleFleetSeat(activeBus, seat),
                );

                if (constraints.maxWidth < 900) {
                  return Column(
                    children: [cards, const SizedBox(height: 16), seatMap],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: cards),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: seatMap),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _FleetHeader extends StatelessWidget {
  const _FleetHeader({required this.onAddBus});

  final VoidCallback onAddBus;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 680;
        const titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Live Fleet & Seat Status',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
                letterSpacing: -0.2,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Tap any bus on the left to inspect which seats are empty (available) and which seats are booked.',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ],
        );

        final button = FilledButton.icon(
          onPressed: onAddBus,
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add New Bus'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.blue,
            foregroundColor: AppColors.text,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [titleBlock, const SizedBox(height: 14), button],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Expanded(child: titleBlock),
            const SizedBox(width: 16),
            button,
          ],
        );
      },
    );
  }
}
