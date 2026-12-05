// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';
import 'bookings_coach_group.dart';
import 'bookings_filter_bar.dart';

class BookingsView extends StatelessWidget {
  const BookingsView({super.key});

  static const _groupMeta = {
    'Rai Bus Premier AC':
        'Dhaka \u2192 Chittagong \u00B7 08:00 AM \u00B7 \u09F3750 / seat',
    'Rai Bus Royal AC':
        "Dhaka \u2192 Cox's Bazar \u00B7 09:30 PM \u00B7 \u09F3950 / seat",
    'Rai Bus Sleeper':
        'Dhaka \u2192 Chittagong \u00B7 10:15 PM \u00B7 \u09F31,250 / seat',
  };

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminController>(
      builder: (c) {
        final filtered = c.bookings.where((b) {
          final busName = b['bus'] ?? 'Rai Bus Premier AC';
          final statusOk =
              c.bookingFilter == 'All' || b['status'] == c.bookingFilter;
          final busOk =
              c.busModelFilter == 'All' ||
              busName.toLowerCase().contains(c.busModelFilter.toLowerCase());
          final text =
              '${b['id']} ${b['name']} ${b['phone']} ${b['route']} $busName'
                  .toLowerCase();
          final searchOk = c.search.isEmpty || text.contains(c.search);
          return statusOk && busOk && searchOk;
        }).toList();

        final grouped = <String, List<Map<String, String>>>{};
        for (final b in filtered) {
          final key = b['bus'] ?? 'Rai Bus Premier AC';
          grouped.putIfAbsent(key, () => []).add(b);
        }
        for (final rows in grouped.values) {
          rows.sort((a, b) {
            final aPriority = a['status'] == 'Pending' ? 0 : 1;
            final bPriority = b['status'] == 'Pending' ? 0 : 1;
            return aPriority.compareTo(bPriority);
          });
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookingsHeaderAndFilters(controller: c),
            const SizedBox(height: 20),
            if (grouped.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: const Text(
                  'No bookings match the selected filters.',
                  style: TextStyle(color: AppColors.muted),
                ),
              )
            else
              for (final entry in grouped.entries)
                BookingsCoachGroup(
                  busName: entry.key,
                  subtitle:
                      _groupMeta[entry.key] ??
                      '${entry.value.first['route']} \u00B7 ${entry.value.first['fare']} / seat',
                  rows: entry.value,
                  onToggleStatus: c.toggleBookingStatus,
                ),
          ],
        );
      },
    );
  }
}
