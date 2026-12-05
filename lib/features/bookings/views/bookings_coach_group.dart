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
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.directions_bus,
                      color: AppColors.amber,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            busName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (confirmed > 0)
                      BookingCountPill(
                        text: '$confirmed Confirmed',
                        color: AppColors.green,
                      ),
                    if (confirmed > 0 && pending > 0) const SizedBox(width: 6),
                    if (pending > 0)
                      BookingCountPill(
                        text: '$pending Pending',
                        color: AppColors.amber,
                      ),
                  ],
                ),
              ],
            ),
          ),
          LayoutBuilder(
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
        ],
      ),
    );
  }
}
