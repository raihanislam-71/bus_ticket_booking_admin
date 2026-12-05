// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/models/bus_model.dart';

class FleetBusCard extends StatelessWidget {
  const FleetBusCard({
    super.key,
    required this.bus,
    required this.active,
    required this.onTap,
    required this.onLongPress,
  });

  final BusModel bus;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final booked = bus.bookedSeatNumbers.length;
    final empty = (bus.seats - booked).clamp(0, bus.seats);
    final isSleeper = bus.coachClass.toLowerCase().contains('sleeper');
    final classColor = isSleeper ? AppColors.amber : AppColors.blueLight;
    final classBg = isSleeper ? AppColors.amber : AppColors.blue;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? AppColors.blue : AppColors.outlineVariant,
              width: active ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              bus.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.text,
                              ),
                            ),
                            _Pill(
                              text: bus.coachClass,
                              bg: classBg.withValues(alpha: 0.15),
                              fg: classColor,
                            ),
                            _Pill(
                              text: '${bus.seats} Seats',
                              bg: AppColors.raised,
                              fg: AppColors.muted,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _subtitle(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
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
                          fontWeight: FontWeight.w600,
                          color: AppColors.amber,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (bus.originalFare != null)
                        Text(
                          '\u09F3${_formatFare(bus.originalFare!)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.outline,
                            decoration: TextDecoration.lineThrough,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.only(top: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.outlineVariant),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$empty Empty \u00B7 $booked Booked',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: active ? AppColors.blue : AppColors.raised,
                        borderRadius: BorderRadius.circular(6),
                        border: active
                            ? null
                            : Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Text(
                        active ? 'Inspecting' : 'View Seats',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _subtitle() {
    final dist = bus.distance.isNotEmpty ? ' \u00B7 ${bus.distance}' : '';
    final arr = bus.arrival.isNotEmpty ? ' \u2192 ${bus.arrival}' : '';
    return '${bus.route}$dist \u00B7 ${bus.departure}$arr';
  }

  String _formatFare(int v) {
    final s = v.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.bg, required this.fg});
  final String text;
  final Color bg, fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: fg),
    ),
  );
}
