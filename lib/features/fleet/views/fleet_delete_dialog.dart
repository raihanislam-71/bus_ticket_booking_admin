// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

enum FleetCardAction { edit, delete }

Future<FleetCardAction?> showFleetActionDialog(
  BuildContext context,
  String busName,
) => showDialog<FleetCardAction>(
  context: context,
  builder: (context) => AlertDialog(
    title: Row(
      children: [
        Expanded(
          child: Text(busName, overflow: TextOverflow.ellipsis),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded, size: 20),
          tooltip: 'Close',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    ),
    content: const Text('Choose an action for this bus:'),
    actions: [
      FilledButton.icon(
        onPressed: () => Navigator.pop(context, FleetCardAction.edit),
        icon: const Icon(Icons.edit_outlined, size: 17),
        label: const Text('Edit'),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.blue,
          foregroundColor: Colors.white,
        ),
      ),
      FilledButton.icon(
        onPressed: () => Navigator.pop(context, FleetCardAction.delete),
        icon: const Icon(Icons.delete_outline, size: 17),
        label: const Text('Delete'),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.danger,
          foregroundColor: Colors.white,
        ),
      ),
    ],
  ),
);

Future<bool?> showFleetDeleteDialog(BuildContext context, String busName) =>
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete bus?'),
        content: Text('Delete $busName from the live fleet?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
