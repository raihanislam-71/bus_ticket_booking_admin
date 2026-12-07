// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'add_bus_layout_controls.dart';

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
    final lastOptions = columns == 3
        ? [3, 4]
        : columns == 4
        ? [4, 5]
        : <int>[];
    final effectiveLast = lastRowSeats > 0
        ? lastRowSeats
        : (columns == 3 ? 3 : 4);
    final minSeats = columns == 3
        ? 12 + effectiveLast
        : columns == 4
        ? 16 + effectiveLast
        : 20;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '3. Bus Features',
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
            for (final feat in {..._allFeatures, ...activeFeatures})
              AddBusFeatureChip(
                label: feat,
                selected: activeFeatures.contains(feat),
                onTap: () => onToggleFeature(feat),
              ),
            AddBusFeatureChip(
              label: '+ Add feature',
              selected: false,
              onTap: () async {
                final controller = TextEditingController();
                final feature = await showDialog<String>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Add bus feature'),
                    content: TextField(
                      controller: controller,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'e.g. GPS Tracking',
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(
                          dialogContext,
                          controller.text.trim(),
                        ),
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                );
                if (feature != null && feature.isNotEmpty) {
                  onToggleFeature(feature);
                }
                controller.dispose();
              },
            ),
          ],
        ),
        const Divider(height: 28, color: AppColors.outlineVariant),
        const Text(
          '4. Seat Selection',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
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
                    'Seats: ${seats == 0 ? '—' : seats}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AddBusLayoutButton(
                    label: '\u2212',
                    active: seats > minSeats,
                    onTap: () {
                      if (seats > minSeats) {
                        onSeatsChanged(seats - (columns > 0 ? columns : 1));
                      }
                    },
                  ),
                  const SizedBox(width: 6),
                  AddBusLayoutButton(
                    label: '+',
                    active: seats > 0,
                    onTap: () => onSeatsChanged(
                      seats == 0
                          ? minSeats
                          : seats < 52
                          ? (seats + (columns > 0 ? columns : 4)).clamp(
                              minSeats,
                              52,
                            )
                          : 52,
                    ),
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
                    AddBusLayoutButton(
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
                    AddBusLayoutButton(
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
