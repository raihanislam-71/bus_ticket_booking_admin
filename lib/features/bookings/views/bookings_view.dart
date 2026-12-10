// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/bus_schedule_helper.dart';
import '../../admin/controllers/admin_controller.dart';
import 'bookings_coach_group.dart';
import 'bookings_filter_bar.dart';

class BookingsView extends StatelessWidget {
  const BookingsView({super.key});

  static bool _isUpcomingTrip(Map<String, String> booking, DateTime now) {
    if (booking['status'] == 'Cancelled') return false;
    final date = BusScheduleHelper.parseStorageDate(booking['travelDate']);
    if (date == null) return true;
    if (date.isBefore(BusScheduleHelper.dateOnly(now))) return false;
    if (date.isAfter(BusScheduleHelper.dateOnly(now))) return true;

    final departure = BusScheduleHelper.parseTimeMinutes(
      booking['departureTime'] ?? '',
    );
    if (departure == null) return true;
    final departureAt = DateTime(
      date.year,
      date.month,
      date.day,
      departure ~/ 60,
      departure % 60,
    );
    return departureAt.isAfter(now);
  }

  static String _tripSubtitle(
    Map<String, String> booking,
    AdminController controller,
  ) {
    final busId = booking['busId'] ?? '';
    final busName = booking['bus'] ?? '';
    final matchingBus = controller.buses.where(
      (item) =>
          (busId.isNotEmpty && item.id == busId) ||
          (busName.isNotEmpty && item.name == busName),
    );
    final bus = matchingBus.isEmpty ? null : matchingBus.first;

    final travelDate = booking['travelDate'] ?? '';
    final time = (booking['departureTime'] ?? '').isNotEmpty
        ? (booking['departureTime'] ?? '')
        : (bus?.departure ?? '');
    final coachClass = (booking['coachClass'] ?? '').isNotEmpty
        ? (booking['coachClass'] ?? '')
        : (bus?.coachClass ?? 'AC');
    final fare = (booking['farePerSeat'] ?? '').isNotEmpty
        ? booking['farePerSeat']
        : '\u09F3${bus?.fare ?? 0}';
    final dateText = BusScheduleHelper.parseStorageDate(travelDate);

    final parts = <String>[
      if (dateText != null)
        BusScheduleHelper.formatDisplayDate(dateText)
      else if (travelDate.isNotEmpty)
        travelDate,
      if (time.isNotEmpty) time,
      '$fare / seat',
      if (coachClass.isNotEmpty) coachClass,
    ];
    return parts.join(' \u00B7 ');
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminController>(
      builder: (c) {
        final now = DateTime.now();
        final filtered = c.upcomingBookings.where((b) {
          final busName = b['bus'] ?? '';
          final coachClass = b['coachClass'] ?? '';
          final statusOk =
              c.bookingFilter == 'All' || b['status'] == c.bookingFilter;
          final busOk =
              c.busModelFilter == 'All' ||
              busName.toLowerCase().contains(c.busModelFilter.toLowerCase()) ||
              coachClass.toLowerCase().contains(c.busModelFilter.toLowerCase());
          final text =
              '${b['id']} ${b['name']} ${b['phone']} ${b['route']} $busName'
                  .toLowerCase();
          final searchOk = c.search.isEmpty || text.contains(c.search);
          return statusOk && busOk && searchOk && _isUpcomingTrip(b, now);
        }).toList();

        final grouped = <String, List<Map<String, String>>>{};
        for (final b in filtered) {
          final key =
              '${b['busId'] ?? ''}|${b['route'] ?? ''}|${b['travelDate'] ?? ''}|${b['departureTime'] ?? ''}';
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
                  busName: entry.value.first['route'] ?? 'Route unavailable',
                  subtitle: _tripSubtitle(entry.value.first, c),
                  rows: entry.value,
                  onToggleStatus: c.toggleBookingStatus,
                ),
          ],
        );
      },
    );
  }
}
