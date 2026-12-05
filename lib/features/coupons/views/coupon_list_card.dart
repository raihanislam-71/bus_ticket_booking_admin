// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/coupon_model.dart';

class CouponListCard extends StatelessWidget {
  const CouponListCard({
    super.key,
    required this.coupons,
    required this.onToggleStatus,
  });

  final List<CouponModel> coupons;
  final ValueChanged<CouponModel> onToggleStatus;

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
            _CouponItemCard(
              coupon: coupons[i],
              onToggle: () => onToggleStatus(coupons[i]),
            ),
            if (i < coupons.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _CouponItemCard extends StatelessWidget {
  const _CouponItemCard({required this.coupon, required this.onToggle});

  final CouponModel coupon;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final codeFg = coupon.isAmberBadge ? AppColors.amber : AppColors.blueLight;
    final codeBg = coupon.isAmberBadge ? AppColors.amber : AppColors.blue;
    final statusColor = coupon.status == 'Active'
        ? AppColors.green
        : coupon.status == 'Scheduled'
        ? AppColors.amber
        : AppColors.muted;
    final statusBg = coupon.status == 'Paused'
        ? AppColors.raised
        : statusColor.withValues(alpha: 0.15);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runAlignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: codeBg.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      coupon.code,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: codeFg,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.raised,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      coupon.campaign,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: onToggle,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    coupon.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: statusColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                coupon.discountLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              Text(
                coupon.usageLabel,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.muted,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            coupon.conditionsLabel,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
