// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/bus_schedule_helper.dart';
import '../../admin/models/bus_model.dart';

class MobileRouteRow extends StatelessWidget {
  const MobileRouteRow({
    super.key,
    required this.bus,
    required this.showBorder,
  });

  final BusModel bus;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: showBorder
            ? const Border(bottom: BorderSide(color: AppColors.outlineVariant))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  bus.route,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              Text(
                '\u09F3${bus.fare}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${routeTimeRange(bus)} \u00B7 ${routeDateLabel(bus, DateTime.now())}',
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${bus.booked} / ${bus.seats} seats sold',
                style: const TextStyle(fontSize: 12, color: AppColors.text),
              ),
              const ActiveBusPill(),
            ],
          ),
        ],
      ),
    );
  }
}

String routeTimeRange(BusModel bus) {
  final arrival = bus.arrival.trim();
  return arrival.isEmpty ? bus.departure : '${bus.departure} \u2013 $arrival';
}

String routeDateLabel(BusModel bus, DateTime now) {
  final nextTrip = bus.nextDeparture(now)?.departureAt;
  return nextTrip == null
      ? 'No upcoming trip'
      : BusScheduleHelper.formatDisplayDate(nextTrip);
}

class RouteTableHeader extends StatelessWidget {
  const RouteTableHeader(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.3,
      color: AppColors.muted,
    ),
  );
}

class ActiveBusPill extends StatelessWidget {
  const ActiveBusPill({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.green.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: AppColors.green,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        const Text(
          'Active Bus',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.green,
          ),
        ),
      ],
    ),
  );
}
