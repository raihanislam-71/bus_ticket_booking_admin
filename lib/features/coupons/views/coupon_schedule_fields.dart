import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'coupon_date_time_field.dart';
import 'coupon_form_fields.dart';

class CouponScheduleFields extends StatelessWidget {
  const CouponScheduleFields({
    super.key,
    required this.start,
    required this.end,
    required this.onStartChanged,
    required this.onEndChanged,
    required this.totalLimit,
    required this.userLimit,
  });

  final DateTime start;
  final DateTime end;
  final ValueChanged<DateTime> onStartChanged;
  final ValueChanged<DateTime> onEndChanged;
  final TextEditingController totalLimit;
  final TextEditingController userLimit;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Divider(height: 28, color: AppColors.outlineVariant),
      const Text(
        'Schedule & Usage Limits',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppColors.amber,
        ),
      ),
      const SizedBox(height: 10),
      couponPair(
        CouponDateTimeField(
          label: 'Start Date & Time',
          value: start,
          onChanged: onStartChanged,
        ),
        CouponDateTimeField(
          label: 'End Date & Time',
          value: end,
          onChanged: onEndChanged,
        ),
      ),
      const SizedBox(height: 10),
      couponPair(
        couponInput('Total Coupon Limit', totalLimit, number: true),
        couponInput('Limit Per User', userLimit, number: true),
      ),
    ],
  );
}
