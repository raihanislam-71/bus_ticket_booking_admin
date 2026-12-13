// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/coupon_model.dart';
import 'coupon_card_actions.dart';
import 'coupon_date_time_field.dart';

class CouponItemCard extends StatelessWidget {
  const CouponItemCard({
    super.key,
    required this.coupon,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final CouponModel coupon;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final codeColor = coupon.isAmberBadge
        ? AppColors.amber
        : AppColors.blueLight;
    final statusColor = switch (coupon.status) {
      'Active' => AppColors.green,
      'Scheduled' => AppColors.amber,
      'Expired' => AppColors.red,
      _ => AppColors.muted,
    };

    return GestureDetector(
      onLongPress: () =>
          showCouponCardActions(context, onEdit: onEdit, onDelete: onDelete),
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 4,
              child: ColoredBox(color: codeColor),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _tag(coupon.code, codeColor),
                      InkWell(
                        onTap: coupon.status == 'Expired' ? null : onToggle,
                        borderRadius: BorderRadius.circular(999),
                        child: _tag(coupon.status, statusColor, filled: true),
                      ),
                      _tag(coupon.campaign, AppColors.blueLight, filled: true),
                      _tag(
                        '${coupon.userLimit} per user',
                        AppColors.muted,
                        filled: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    coupon.discountLabel,
                    style: const TextStyle(
                      fontSize: 30,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${coupon.discountType == 'percent' ? 'Percentage' : 'Flat'} discount coupon',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Usage',
                        style: TextStyle(fontSize: 14, color: AppColors.muted),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          coupon.usageLabel,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: coupon.usageProgress,
                      minHeight: 8,
                      backgroundColor: AppColors.raised,
                      valueColor: AlwaysStoppedAnimation(codeColor),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: AppColors.outlineVariant),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 16,
                    runSpacing: 10,
                    children: [
                      _CouponCondition(
                        label: 'Min Spend',
                        value: '\u09F3${coupon.minSpend}',
                      ),
                      _CouponCondition(label: 'Routes', value: coupon.route),
                      _CouponCondition(
                        label: 'Min Seats',
                        value: '${coupon.minSeats}',
                      ),
                      _CouponCondition(
                        label: 'Valid',
                        value:
                            '${coupon.startDateTime == null ? '—' : couponDateLabel(coupon.startDateTime!)} → ${coupon.endDateTime == null ? '—' : couponDateLabel(coupon.endDateTime!)}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String text, Color color, {bool filled = false}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: filled ? 0.15 : 0.12),
      borderRadius: BorderRadius.circular(999),
      border: filled ? null : Border.all(color: color.withValues(alpha: 0.4)),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
    ),
  );
}

class _CouponCondition extends StatelessWidget {
  const _CouponCondition({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      style: const TextStyle(fontSize: 13, color: AppColors.muted),
      children: [
        TextSpan(text: '$label '),
        TextSpan(
          text: value,
          style: const TextStyle(
            color: AppColors.text,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
