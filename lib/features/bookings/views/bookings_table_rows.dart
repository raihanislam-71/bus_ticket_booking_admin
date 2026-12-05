// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'bookings_pills.dart';

class BookingsDesktopTable extends StatelessWidget {
  const BookingsDesktopTable({
    super.key,
    required this.rows,
    required this.onToggleStatus,
  });

  final List<Map<String, String>> rows;
  final ValueChanged<Map<String, String>> onToggleStatus;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 760),
        child: DataTable(
          headingRowHeight: 42,
          dataRowMinHeight: 54,
          dataRowMaxHeight: 58,
          dividerThickness: 1,
          columns: const [
            DataColumn(label: _Th('BOOKING ID')),
            DataColumn(label: _Th('PASSENGER & PHONE')),
            DataColumn(label: _Th('SEAT')),
            DataColumn(label: _Th('METHOD')),
            DataColumn(label: _Th('FARE'), numeric: true),
            DataColumn(label: _Th('STATUS')),
            DataColumn(label: _Th('ACTION'), numeric: true),
          ],
          rows: [
            for (final b in rows)
              DataRow(
                cells: [
                  DataCell(
                    Text(
                      b['id'] ?? '',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.text,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      '${b['name']} \u00B7 ${b['phone']}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      'Seat ${b['seat']}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      b['method'] ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      b['fare'] ?? '',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.amber,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  DataCell(
                    BookingCountPill(
                      text: b['status'] ?? 'Pending',
                      color: b['status'] == 'Confirmed'
                          ? AppColors.green
                          : AppColors.amber,
                    ),
                  ),
                  DataCell(
                    BookingActionBtn(
                      isPending: b['status'] == 'Pending',
                      onTap: () => onToggleStatus(b),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class BookingsMobileRow extends StatelessWidget {
  const BookingsMobileRow({
    super.key,
    required this.row,
    required this.showBorder,
    required this.onToggle,
  });

  final Map<String, String> row;
  final bool showBorder;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isConfirmed = row['status'] == 'Confirmed';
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
                  row['id'] ?? '',
                  style: const TextStyle(fontSize: 12, color: AppColors.text),
                ),
              ),
              Text(
                row['fare'] ?? '',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${row['name']} \u00B7 ${row['phone']}',
            style: const TextStyle(fontSize: 14, color: AppColors.text),
          ),
          const SizedBox(height: 2),
          Text(
            'Seat ${row['seat']} \u00B7 ${row['method']}',
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BookingCountPill(
                text: row['status'] ?? 'Pending',
                color: isConfirmed ? AppColors.green : AppColors.amber,
              ),
              BookingActionBtn(isPending: !isConfirmed, onTap: onToggle),
            ],
          ),
        ],
      ),
    );
  }
}

class _Th extends StatelessWidget {
  const _Th(this.text);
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
