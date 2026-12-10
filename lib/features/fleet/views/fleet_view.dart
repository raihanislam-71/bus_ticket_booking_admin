// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';
import '../../admin/models/bus_model.dart';
import '../../pos/views/pos_checkout_card.dart';
import '../../pos/views/pos_ticket_actions.dart';
import 'fleet_bus_card.dart';
import 'fleet_delete_dialog.dart';
import 'fleet_search_bar.dart';
import 'fleet_seat_map.dart';

class FleetView extends StatefulWidget {
  const FleetView({super.key});

  @override
  State<FleetView> createState() => _FleetViewState();
}

class _FleetViewState extends State<FleetView> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _fromCtrl = TextEditingController();
  final _toCtrl = TextEditingController();
  String _coachType = 'All';
  PosReceipt? _receipt;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _fromCtrl.dispose();
    _toCtrl.dispose();
    super.dispose();
  }

  List<BusModel> _filterBuses(List<BusModel> all) {
    final fromQ = _fromCtrl.text.trim().toLowerCase();
    final toQ = _toCtrl.text.trim().toLowerCase();
    final now = DateTime.now();
    return all.where((b) {
      final parts = b.route.split(RegExp(r'\s*(?:→|->)\s*'));
      final fromPlace = parts.isNotEmpty ? parts.first.toLowerCase() : '';
      final toPlace = parts.length > 1 ? parts.last.toLowerCase() : '';
      final fromOk = fromQ.isEmpty ||
          fromPlace.contains(fromQ) ||
          b.name.toLowerCase().contains(fromQ);
      final toOk = toQ.isEmpty || toPlace.contains(toQ);
      final coachOk = _coachType == 'All' || b.coachClass == _coachType;
      return fromOk && toOk && coachOk;
    }).toList()
      ..sort((a, b) => BusModel.compareByNextDeparture(a, b, now));
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminController>(
      builder: (c) {
        final filtered = _filterBuses(c.buses);
        if (c.buses.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FleetHeader(searchBar: _buildSearchBar()),
              const SizedBox(height: 22),
              const Center(child: Text('No buses in the fleet.')),
            ],
          );
        }
        final activeBus = c.buses.firstWhere(
          (b) => b.id == c.selectedBusId,
          orElse: () => filtered.isNotEmpty ? filtered.first : c.buses.first,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _FleetHeader(searchBar: _buildSearchBar()),
            const SizedBox(height: 22),
            LayoutBuilder(
              builder: (context, constraints) {
                final cards = filtered.isEmpty
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.outlineVariant),
                        ),
                        child: const Text(
                          'No buses match your Start, End, or Coach Type filter.',
                          style: TextStyle(color: AppColors.muted),
                        ),
                      )
                    : Column(
                        children: [
                          for (final bus in filtered)
                            FleetBusCard(
                              bus: bus,
                              active: c.selectedBusId == bus.id,
                              preBookingCount: c.preBookingCountForBus(bus),
                              onTap: () => _selectBus(c, bus),
                              onLongPress: () => _handleLongPress(c, bus),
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

                final desktopListHeight = math.max(
                  920.0,
                  MediaQuery.sizeOf(context).height - 130,
                );
                final scrollableCards = filtered.isEmpty
                    ? cards
                    : SizedBox(
                        height: desktopListHeight,
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(
                            context,
                          ).copyWith(scrollbars: false),
                          child: ListView.builder(
                            itemCount: filtered.length,
                            itemBuilder: (_, index) {
                              final bus = filtered[index];
                              return FleetBusCard(
                                bus: bus,
                                active: c.selectedBusId == bus.id,
                                preBookingCount: c.preBookingCountForBus(bus),
                                onTap: () => _selectBus(c, bus),
                                onLongPress: () => _handleLongPress(c, bus),
                              );
                            },
                          ),
                        ),
                      );

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: scrollableCards),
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

  Widget _buildSearchBar() => FleetSearchBar(
    fromCtrl: _fromCtrl,
    toCtrl: _toCtrl,
    coachType: _coachType,
    hasFilters:
        _fromCtrl.text.isNotEmpty ||
        _toCtrl.text.isNotEmpty ||
        _coachType != 'All',
    onCoachTypeChanged: (v) => setState(() => _coachType = v),
    onChanged: () => setState(() {}),
    onClear: () => setState(() {
      _fromCtrl.clear();
      _toCtrl.clear();
      _coachType = 'All';
    }),
  );

  void _selectBus(AdminController controller, BusModel bus) {
    controller.selectBus(bus);
    setState(() => _receipt = null);
  }

  Future<void> _handleLongPress(AdminController controller, BusModel bus) async {
    final action = await showFleetActionDialog(context, bus.name);
    if (!mounted) return;
    if (action == FleetCardAction.edit) {
      controller.startEditBus(bus);
    } else if (action == FleetCardAction.delete) {
      await _confirmDelete(controller, bus);
    }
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
  const _FleetHeader({required this.searchBar});

  final Widget searchBar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 860;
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

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [titleBlock, const SizedBox(height: 14), searchBar],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Expanded(child: titleBlock),
            const SizedBox(width: 16),
            searchBar,
          ],
        );
      },
    );
  }
}
