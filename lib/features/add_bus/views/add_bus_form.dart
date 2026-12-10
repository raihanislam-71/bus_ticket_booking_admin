// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class AddBusForm extends StatelessWidget {
  const AddBusForm({
    super.key,
    required this.imageSection,
    required this.identityFields,
    required this.routeFields,
    required this.scheduleSection,
    required this.layoutSection,
    required this.onPublish,
    this.isPublishing = false,
    this.isEditing = false,
  });

  final Widget imageSection;
  final Widget identityFields;
  final Widget routeFields;
  final Widget scheduleSection;
  final Widget layoutSection;
  final VoidCallback onPublish;
  final bool isPublishing;
  final bool isEditing;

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
        imageSection,
        const Divider(height: 32, color: AppColors.outlineVariant),
        identityFields,
        const Divider(height: 32, color: AppColors.outlineVariant),
        routeFields,
        const Divider(height: 32, color: AppColors.outlineVariant),
        scheduleSection,
        const Divider(height: 32, color: AppColors.outlineVariant),
        layoutSection,
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: isPublishing ? null : onPublish,
            icon: isPublishing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.publish, size: 18),
            label: Text(
              isPublishing
                  ? 'Uploading & Saving...'
                  : (isEditing ? 'Save & Update Bus' : 'Create & Publish Bus'),
            ),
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
