// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class AddBusForm extends StatelessWidget {
  const AddBusForm({
    super.key,
    required this.identityFields,
    required this.routeFields,
    required this.layoutSection,
    required this.onPublish,
  });

  final Widget identityFields;
  final Widget routeFields;
  final Widget layoutSection;
  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.outlineVariant),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        identityFields,
        const Divider(height: 32, color: AppColors.outlineVariant),
        routeFields,
        const Divider(height: 32, color: AppColors.outlineVariant),
        layoutSection,
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: onPublish,
            icon: const Icon(Icons.publish, size: 18),
            label: const Text('Create & Publish Bus'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.blue,
              foregroundColor: AppColors.text,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
