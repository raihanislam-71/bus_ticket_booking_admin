// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

Future<void> showCouponCardActions(
  BuildContext context, {
  required VoidCallback onEdit,
  required VoidCallback onDelete,
}) async {
  final action = await showDialog<_CouponAction>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.card,
      title: Row(
        children: [
          const Expanded(child: Text('Coupon actions')),
          IconButton(
            tooltip: 'Close',
            visualDensity: VisualDensity.compact,
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: AppColors.muted),
          ),
        ],
      ),
      content: const Text('Choose what you want to do with this coupon.'),
      actions: [
        TextButton.icon(
          onPressed: () => Navigator.pop(context, _CouponAction.edit),
          style: TextButton.styleFrom(
            backgroundColor: AppColors.blue,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            shape: const StadiumBorder(),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, _CouponAction.delete),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.danger,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Delete'),
        ),
      ],
    ),
  );

  if (action == _CouponAction.edit) onEdit();
  if (action == _CouponAction.delete) onDelete();
}

enum _CouponAction { edit, delete }
