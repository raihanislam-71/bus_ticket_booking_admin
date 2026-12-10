// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/models/bus_model.dart';
import 'fleet_bus_card_parts.dart';

class FleetBusCard extends StatelessWidget {
  const FleetBusCard({
    super.key,
    required this.bus,
    required this.active,
    required this.onTap,
    required this.onLongPress,
    this.preBookingCount = 0,
  });

  final BusModel bus;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final int preBookingCount;

  @override
  Widget build(BuildContext context) {
    final booked = bus.bookedSeatNumbers.length;
    final empty = (bus.seats - booked).clamp(0, bus.seats);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? AppColors.blue : AppColors.outlineVariant,
              width: active ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.directions_bus_rounded,
                    size: 20,
                    color: AppColors.blue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      bus.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '\u09F3${bus.fare}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.amber,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (bus.originalFare != null)
                        Text(
                          '\u09F3${_formatFare(bus.originalFare!)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.outline,
                            decoration: TextDecoration.lineThrough,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FleetInfoPill(
                    icon: Icons.airline_seat_flat_outlined,
                    text: bus.coachClass == 'AC Sleeper'
                        ? 'Sleeper'
                        : bus.coachClass,
                  ),
                  FleetInfoPill(
                    icon: Icons.event_seat_outlined,
                    text: '${bus.seats} Seats',
                  ),
                  FleetInfoPill(
                    icon: Icons.calendar_today_outlined,
                    text: bus.scheduleLabel,
                  ),
                  FleetInfoPill(
                    icon: Icons.confirmation_number_outlined,
                    text: 'Pre-book ${bus.advanceBookingDays}d',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FleetRouteBlock(route: bus.route, metaText: _metaText()),
              const Divider(height: 24, color: AppColors.outlineVariant),
              FleetNextTripBlock(tripLabel: bus.nextTripLabel()),
              const Divider(height: 24, color: AppColors.outlineVariant),
              FleetCardFooter(
                empty: empty,
                booked: booked,
                preBooked: preBookingCount,
                active: active,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _metaText() {
    final parts = <String>[];
    if (bus.distance.isNotEmpty) parts.add(bus.distance);
    final time = bus.arrival.isNotEmpty
        ? '${bus.departure} \u2013 ${bus.arrival}'
        : bus.departure;
    if (time.isNotEmpty) parts.add(time);
    return parts.join(' \u00B7 ');
  }

  String _formatFare(int v) {
    final s = v.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }
}
