// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'add_bus_fields.dart';

class AddBusScheduleSection extends StatelessWidget {
  const AddBusScheduleSection({
    super.key,
    required this.intervalDays,
    required this.advanceBookingDays,
    required this.startDate,
    required this.onIntervalChanged,
    required this.onAdvanceDaysChanged,
    required this.onPickStartDate,
  });

  final int intervalDays;
  final int advanceBookingDays;
  final String startDate;
  final ValueChanged<int> onIntervalChanged;
  final ValueChanged<int> onAdvanceDaysChanged;
  final VoidCallback onPickStartDate;

  static const _intervalOptions = [1, 2, 3, 4, 5, 7, 10, 15];
  static const _advanceOptions = [1, 2, 3, 4, 5, 6, 7, 10, 12, 15];

  @override
  Widget build(BuildContext context) {
    final intervalItems = _intervalOptions.contains(intervalDays)
        ? _intervalOptions
        : ([..._intervalOptions, intervalDays]..sort());
    final advanceItems = _advanceOptions.contains(advanceBookingDays)
        ? _advanceOptions
        : ([..._advanceOptions, advanceBookingDays]..sort());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '3. Schedule & Pre-Booking Window',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 14),
        StitchTwoCol(
          left: _dropdownField(
            label: 'Bus Run Frequency',
            value: intervalDays,
            items: intervalItems,
            itemLabel: (d) => d == 1 ? 'Daily (Every day)' : 'Every $d days',
            onChanged: onIntervalChanged,
          ),
          right: _dropdownField(
            label: 'Pre-Book Allowed (Advance)',
            value: advanceBookingDays,
            items: advanceItems,
            itemLabel: (d) => 'Up to $d days ahead',
            onChanged: onAdvanceDaysChanged,
          ),
        ),
        const SizedBox(height: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Schedule Start Date',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: onPickStartDate,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: AppColors.blueLight,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      startDate,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.text,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Change',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.blueLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _dropdownField({
    required String label,
    required int value,
    required List<int> items,
    required String Function(int) itemLabel,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value,
              isExpanded: true,
              dropdownColor: AppColors.card,
              style: const TextStyle(fontSize: 13, color: AppColors.text),
              items: items
                  .map(
                    (item) => DropdownMenuItem<int>(
                      value: item,
                      child: Text(itemLabel(item)),
                    ),
                  )
                  .toList(),
              onChanged: (next) {
                if (next != null) onChanged(next);
              },
            ),
          ),
        ),
      ],
    );
  }
}
