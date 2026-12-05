// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/models/bus_model.dart';

class FleetSeatMapDetails extends StatelessWidget {
  const FleetSeatMapDetails({super.key, required this.bus});

  final BusModel bus;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.outlineVariant),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            _Meta(Icons.airline_seat_recline_extra, bus.coachClass),
            _Meta(Icons.route_outlined, bus.route),
            _Meta(Icons.schedule, '${bus.departure} · ${bus.arrival}'),
            _Meta(Icons.payments_outlined, '৳${bus.fare} / seat'),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(
              Icons.view_module_outlined,
              size: 16,
              color: AppColors.blueLight,
            ),
            const SizedBox(width: 7),
            const Expanded(
              child: Text(
                'Seat layout from Add Bus & Details',
                style: TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ),
            Text(
              '${bus.effectiveColumns} columns · ${bus.effectiveLastRowSeats} rear seats',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class FleetSeatLegend extends StatelessWidget {
  const FleetSeatLegend({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 16,
    runSpacing: 8,
    children: [
      _SeatKey(color: AppColors.text, label: 'Available'),
      _SeatKey(color: AppColors.amber, label: 'Selected'),
      _SeatKey(color: AppColors.green, label: 'Booked'),
    ],
  );
}

class _SeatKey extends StatelessWidget {
  const _SeatKey({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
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
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
    ],
  );
}

class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14, color: AppColors.muted),
      const SizedBox(width: 5),
      Text(text, style: const TextStyle(fontSize: 11, color: AppColors.text)),
    ],
  );
}
