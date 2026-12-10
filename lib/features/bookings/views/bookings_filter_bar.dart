// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';
import 'bookings_pills.dart';

class BookingsHeaderAndFilters extends StatelessWidget {
  const BookingsHeaderAndFilters({super.key, required this.controller});

  final AdminController controller;

  static const _busFilters = [
    ('All', 'All Coaches'),
    ('Premier AC', 'Premier AC'),
    ('Royal AC', 'Royal AC'),
    ('Sleeper', 'Sleeper'),
  ];

  @override
  Widget build(BuildContext context) {
    final allCount = controller.upcomingBookings.length;
    final confirmedCount = controller.upcomingBookings
        .where((b) => b['status'] == 'Confirmed')
        .length;
    final pendingCount = controller.upcomingBookings
        .where((b) => b['status'] == 'Pending')
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 720;
            const titleBlock = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bookings Management',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                    letterSpacing: -0.2,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Grouped by bus model so you can see Confirmed and Pending tickets per coach at a glance.',
                  style: TextStyle(fontSize: 14, color: AppColors.muted),
                ),
              ],
            );

            final searchBox = SizedBox(
              width: compact ? double.infinity : 288,
              child: TextField(
                onChanged: controller.setSearch,
                style: const TextStyle(fontSize: 13, color: AppColors.text),
                decoration: InputDecoration(
                  hintText: 'Search RB1796... or passenger',
                  hintStyle: const TextStyle(color: AppColors.outline),
                  filled: true,
                  fillColor: AppColors.card,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppColors.outlineVariant,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppColors.outlineVariant,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.blue),
                  ),
                ),
              ),
            );

            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [titleBlock, const SizedBox(height: 14), searchBox],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(child: titleBlock),
                const SizedBox(width: 16),
                searchBox,
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final statusTabs = Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Wrap(
                spacing: 2,
                runSpacing: 4,
                children: [
                  BookingStatusTab(
                    label: 'All ($allCount)',
                    active: controller.bookingFilter == 'All',
                    onTap: () => controller.filterBookings('All'),
                  ),
                  BookingStatusTab(
                    label: 'Confirmed ($confirmedCount)',
                    active: controller.bookingFilter == 'Confirmed',
                    onTap: () => controller.filterBookings('Confirmed'),
                  ),
                  BookingStatusTab(
                    label: 'Pending ($pendingCount)',
                    active: controller.bookingFilter == 'Pending',
                    onTap: () => controller.filterBookings('Pending'),
                  ),
                ],
              ),
            );
            final coachFilters = Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final item in _busFilters)
                  BookingBusChip(
                    label: item.$2,
                    active: controller.busModelFilter == item.$1,
                    onTap: () => controller.filterBusModel(item.$1),
                  ),
              ],
            );

            if (constraints.maxWidth < 920) {
              return Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 12,
                children: [statusTabs, coachFilters],
              );
            }
            return Row(children: [statusTabs, const Spacer(), coachFilters]);
          },
        ),
      ],
    );
  }
}
