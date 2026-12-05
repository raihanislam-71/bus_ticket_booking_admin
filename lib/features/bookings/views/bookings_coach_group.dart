// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'bookings_pills.dart';
import 'bookings_table_rows.dart';

class BookingsCoachGroup extends StatelessWidget {
  const BookingsCoachGroup({
    super.key,
    required this.busName,
    required this.subtitle,
    required this.rows,
    required this.onToggleStatus,
  });

  final String busName;
  final String subtitle;
  final List<Map<String, String>> rows;
  final ValueChanged<Map<String, String>> onToggleStatus;

  @override
  Widget build(BuildContext context) {
    final confirmed = rows.where((r) => r['status'] == 'Confirmed').length;
    final pending = rows.where((r) => r['status'] == 'Pending').length;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: PageStorageKey(busName),
        initiallyExpanded: true,
        maintainState: true,
        tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        childrenPadding: EdgeInsets.zero,
        backgroundColor: AppColors.tileHeader,
        collapsedBackgroundColor: AppColors.tileHeader,
        iconColor: AppColors.muted,
        collapsedIconColor: AppColors.muted,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        leading: const Icon(
          Icons.directions_bus,
          color: AppColors.amber,
          size: 19,
        ),
        title: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 6,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  busName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (confirmed > 0)
                  BookingCountPill(
                    text: '$confirmed Confirmed',
                    color: AppColors.green,
                  ),
                if (pending > 0)
                  BookingCountPill(
                    text: '$pending Pending',
                    color: AppColors.amber,
                  ),
              ],
            ),
          ],
        ),
        children: [
          Container(
            width: double.infinity,
            color: AppColors.surface,
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 760) {
                  return Column(
                    children: [
                      for (int i = 0; i < rows.length; i++)
                        BookingsMobileRow(
                          row: rows[i],
                          showBorder: i < rows.length - 1,
                          onToggle: () => onToggleStatus(rows[i]),
                        ),
                    ],
                  );
                }
                return BookingsDesktopTable(
                  rows: rows,
                  onToggleStatus: onToggleStatus,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
