// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'no_scrollbar_behavior.dart';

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
    return SizedBox(
      height: panelHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 12),
            child: Text(
              '${buses.length} Buses',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),
          Expanded(
            child: ScrollConfiguration(
              behavior: const NoScrollbarBehavior(),
              child: ListView.builder(
                primary: false,
                padding: const EdgeInsets.only(bottom: 12),
                itemCount: buses.length,
                itemBuilder: (context, index) => _BusChoice(
                  bus: buses[index],
                  selected: index == selectedIndex,
                  onTap: () => onSelect(index),
                ),
              ),
            ),
          ),
        ],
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
    final route = (bus['route'] as String?) ?? '';
    final name = (bus['name'] as String?) ?? '';
    final coachClass = (bus['coachClass'] as String?) ?? '';
    final schedule = (bus['schedule'] as String?) ?? '';
    final rating = (bus['rating'] as String?) ?? '0';
    final accent = selected ? AppColors.amber : AppColors.text;

    return Padding(
      padding: const EdgeInsets.all(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        hoverColor: AppColors.text.withValues(alpha: 0.04),
        splashColor: AppColors.amber.withValues(alpha: 0.08),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? AppColors.amber.withValues(alpha: 0.55)
                  : AppColors.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 48,
                decoration: BoxDecoration(
                  color: selected ? AppColors.amber : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.directions_bus, size: 22, color: accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      route.isNotEmpty ? route : name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    if (route.isNotEmpty && name.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 6,
                      children: [
                        if (coachClass.isNotEmpty) _MetaTag(icon: Icons.ac_unit, label: coachClass),
                        if (schedule.isNotEmpty) _MetaTag(icon: Icons.schedule, label: schedule),
                        _MetaTag(icon: Icons.chat_bubble_outline, label: '${reviews.length} reviews'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                rating,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.amber),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.star, size: 15, color: AppColors.amber),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right, size: 18, color: selected ? AppColors.amber : AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaTag extends StatelessWidget {
  const _MetaTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(5),
      border: Border.all(
        color: AppColors.outlineVariant.withValues(alpha: 0.45),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: AppColors.muted),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
      ],
    ),
  );
}
