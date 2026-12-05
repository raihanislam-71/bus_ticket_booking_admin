// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class AddBusFeatureChip extends StatelessWidget {
  const AddBusFeatureChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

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

class AddBusLayoutButton extends StatelessWidget {
  const AddBusLayoutButton({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
  });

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
