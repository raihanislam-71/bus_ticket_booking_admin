// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class ReviewsBusList extends StatelessWidget {
  const ReviewsBusList({
    super.key,
    required this.buses,
    required this.selectedIndex,
    required this.onSelect,
  });
  final List<Map<String, dynamic>> buses;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final panelHeight = (MediaQuery.sizeOf(context).height - 180)
        .clamp(320.0, 900.0)
        .toDouble();
    final reviewCount = buses.fold<int>(
      0,
      (count, bus) => count + (bus['reviews'] as List).length,
    );
    return SizedBox(
      height: panelHeight,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Fleet Coaches',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  Text(
                    '${buses.length} Buses · $reviewCount Reviews',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.outlineVariant),
            Expanded(
              child: ListView.builder(
                primary: false,
                padding: const EdgeInsets.all(8),
                itemCount: buses.length,
                itemBuilder: (context, index) => _BusChoice(
                  bus: buses[index],
                  selected: index == selectedIndex,
                  onTap: () => onSelect(index),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BusChoice extends StatelessWidget {
  const _BusChoice({
    required this.bus,
    required this.selected,
    required this.onTap,
  });
  final Map<String, dynamic> bus;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reviews = bus['reviews'] as List;
    final color = selected ? AppColors.amber : AppColors.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? AppColors.tileHeader : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selected
                    ? AppColors.amber.withValues(alpha: 0.6)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.directions_bus, size: 20, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bus['name'] as String,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${bus['route']} · ${reviews.length} Reviews',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${bus['rating']} ★',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Icon(Icons.chevron_right, size: 20, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
