// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class AddBusLayoutSection extends StatelessWidget {
  const AddBusLayoutSection({
    super.key,
    required this.activeFeatures,
    required this.onToggleFeature,
    required this.seats,
    required this.onSeatsChanged,
    required this.columns,
    required this.onColumnsChanged,
    required this.lastRowSeats,
    required this.onLastRowChanged,
  });

  final Set<String> activeFeatures;
  final ValueChanged<String> onToggleFeature;
  final int seats;
  final ValueChanged<int> onSeatsChanged;
  final int columns;
  final ValueChanged<int> onColumnsChanged;
  final int lastRowSeats;
  final ValueChanged<int> onLastRowChanged;

  static const _allFeatures = ['AC', 'WIFI', 'Comfortable', 'USB Charging'];

  @override
  Widget build(BuildContext context) {
    final lastOptions = columns == 3 ? [3, 4] : [4, 5];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '3. Bus Features & Seat Layout',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final feat in _allFeatures)
              _FeatureChip(
                label: feat,
                selected: activeFeatures.contains(feat),
                onTap: () => onToggleFeature(feat),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 10,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Seats: $seats',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _SquareBtn(
                    label: '\u2212',
                    active: true,
                    onTap: () => onSeatsChanged(seats > 16 ? seats - 1 : 16),
                  ),
                  const SizedBox(width: 6),
                  _SquareBtn(
                    label: '+',
                    active: true,
                    onTap: () => onSeatsChanged(seats < 52 ? seats + 1 : 52),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Col:',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                  const SizedBox(width: 6),
                  for (final col in [3, 4]) ...[
                    _SquareBtn(
                      label: '$col',
                      active: columns == col,
                      onTap: () => onColumnsChanged(col),
                    ),
                    if (col == 3) const SizedBox(width: 4),
                  ],
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Last:',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                  const SizedBox(width: 6),
                  for (int i = 0; i < lastOptions.length; i++) ...[
                    _SquareBtn(
                      label: '${lastOptions[i]}',
                      active: lastRowSeats == lastOptions[i],
                      onTap: () => onLastRowChanged(lastOptions[i]),
                    ),
                    if (i == 0) const SizedBox(width: 4),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(999),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? AppColors.blue : AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: selected ? null : Border.all(color: AppColors.outlineVariant),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: selected ? AppColors.text : AppColors.muted,
        ),
      ),
    ),
  );
}

class _SquareBtn extends StatelessWidget {
  const _SquareBtn({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(6),
    child: Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? AppColors.blue : AppColors.card,
        borderRadius: BorderRadius.circular(6),
        border: active ? null : Border.all(color: AppColors.outlineVariant),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: active ? AppColors.text : AppColors.muted,
        ),
      ),
    ),
  );
}
