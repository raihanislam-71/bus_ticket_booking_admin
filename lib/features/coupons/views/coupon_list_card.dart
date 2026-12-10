// ignore_for_file: deprecated_member_use
import 'package:bus_ticket_booking_admin/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

import '../models/coupon_model.dart';
import 'coupon_item_card.dart';

class CouponListCard extends StatelessWidget {
  const CouponListCard({
    super.key,
    required this.coupons,
    required this.onToggleStatus,
    required this.onEdit,
    required this.onDelete,
  });

  final List<CouponModel> coupons;
  final ValueChanged<CouponModel> onToggleStatus;
  final ValueChanged<CouponModel> onEdit;
  final ValueChanged<CouponModel> onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Active & Scheduled Coupons',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              Text(
                'Live in passenger app',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < coupons.length; i++) ...[
            CouponItemCard(
              coupon: coupons[i],
              onToggle: () => onToggleStatus(coupons[i]),
              onEdit: () => onEdit(coupons[i]),
              onDelete: () => onDelete(coupons[i]),
            ),
            if (i < coupons.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
