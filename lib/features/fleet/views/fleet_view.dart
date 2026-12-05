// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';
import '../../admin/models/bus_model.dart';
import '../../pos/views/pos_checkout_card.dart';
import '../../pos/views/pos_ticket_actions.dart';
import 'fleet_bus_card.dart';
import 'fleet_delete_dialog.dart';
import 'fleet_seat_map.dart';

class FleetView extends StatefulWidget {
  const FleetView({super.key});

  @override
  State<FleetView> createState() => _FleetViewState();
}

class _FleetViewState extends State<FleetView> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  PosReceipt? _receipt;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminController>(
      builder: (c) {
        final filtered = c.buses
            .where((b) => b.name.toLowerCase().contains(c.search))
            .toList();
        if (c.buses.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FleetHeader(onAddBus: () => c.go('addbus')),
              const SizedBox(height: 22),
              const Center(child: Text('No buses in the fleet.')),
            ],
          );
        }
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
                        onTap: () => _selectBus(c, bus),
                        onLongPress: () => _confirmDelete(c, bus),
                      ),
                  ],
                );
                final seatMap = FleetSeatMap(
                  bus: activeBus,
                  selectedSeats: c.selectedSeats,
                  onSelectSeat: c.toggleSeat,
                );
                final checkout = PosCheckoutCard(
                  controller: c,
                  bus: activeBus,
                  nameCtrl: _name,
                  phoneCtrl: _phone,
                  receipt: _receipt,
                  onIssue: () {
                    final receipt = issueCounterTicket(
                      c,
                      _name,
                      _phone,
                      activeBus.fare,
                    );
                    if (receipt != null) setState(() => _receipt = receipt);
                  },
                );
                final operations = Column(
                  children: [seatMap, const SizedBox(height: 16), checkout],
                );

                if (constraints.maxWidth < 900) {
                  return Column(
                    children: [cards, const SizedBox(height: 16), operations],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: cards),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: operations),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _selectBus(AdminController controller, BusModel bus) {
    controller.selectBus(bus);
    setState(() => _receipt = null);
  }

  Future<void> _confirmDelete(AdminController controller, BusModel bus) async {
    final shouldDelete = await showFleetDeleteDialog(context, bus.name);
    if (shouldDelete == true) {
      controller.removeBus(bus);
      setState(() => _receipt = null);
    }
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
              'Live Fleet & Counter POS',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
                letterSpacing: -0.2,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Inspect live seats and issue paid walk-in tickets from one screen.',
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
