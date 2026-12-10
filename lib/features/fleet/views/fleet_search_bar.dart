// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class FleetSearchBar extends StatelessWidget {
  const FleetSearchBar({
    super.key,
    required this.fromCtrl,
    required this.toCtrl,
    required this.coachType,
    required this.onCoachTypeChanged,
    required this.onChanged,
    required this.onClear,
    required this.hasFilters,
  });

  final TextEditingController fromCtrl;
  final TextEditingController toCtrl;
  final String coachType;
  final ValueChanged<String> onCoachTypeChanged;
  final VoidCallback onChanged;
  final VoidCallback onClear;
  final bool hasFilters;

  static const _coachOptions = ['All', 'AC', 'AC Sleeper', 'Non AC'];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _field(controller: fromCtrl, hint: 'Start (From)', width: 175),
        _field(controller: toCtrl, hint: 'End (To)', width: 175),
        _coachDropdown(),
        if (hasFilters)
          IconButton(
            onPressed: onClear,
            tooltip: 'Clear filters',
            icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.muted),
          ),
      ],
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required double width,
  }) {
    return SizedBox(
      width: width,
      height: 44,
      child: TextField(
        controller: controller,
        onChanged: (_) => onChanged(),
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(fontSize: 13, color: AppColors.text),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.muted),
          prefixIconConstraints: const BoxConstraints(minWidth: 34),
          filled: true,
          fillColor: AppColors.card,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.outlineVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.outlineVariant),
          ),
        ),
      ),
    );
  }

  Widget _coachDropdown() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _coachOptions.contains(coachType) ? coachType : 'All',
          dropdownColor: AppColors.card,
          style: const TextStyle(fontSize: 12.5, color: AppColors.text),
          items: _coachOptions
              .map((t) => DropdownMenuItem<String>(value: t, child: Text(t)))
              .toList(),
          onChanged: (next) {
            if (next != null) onCoachTypeChanged(next);
          },
        ),
      ),
    );
  }
}
