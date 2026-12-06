// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class PaymentsHeader extends StatelessWidget {
  const PaymentsHeader({super.key, required this.onManageCoupons});

  final VoidCallback onManageCoupons;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        const titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payments & Receiving Control',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
                letterSpacing: -0.2,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Set MFS receiving numbers for passenger bookings and manage multi-bank card payment gateways.',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ],
        );

        final couponsBtn = OutlinedButton.icon(
          onPressed: onManageCoupons,
          icon: const Icon(
            Icons.local_activity,
            size: 18,
            color: AppColors.amber,
          ),
          label: const Text('Manage Coupons'),
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.card,
            foregroundColor: AppColors.text,
            side: const BorderSide(color: AppColors.outlineVariant),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [titleBlock, const SizedBox(height: 14), couponsBtn],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Expanded(child: titleBlock),
            const SizedBox(width: 16),
            couponsBtn,
          ],
        );
      },
    );
  }
}
