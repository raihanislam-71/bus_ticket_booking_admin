// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';
import '../controllers/coupons_controller.dart';
import 'coupon_campaign_field.dart';
import 'coupon_date_time_field.dart';
import 'coupon_form_fields.dart';
import 'coupon_schedule_fields.dart';

class CouponBuilderCard extends StatefulWidget {
  const CouponBuilderCard({super.key, required this.controller});

  final CouponsController controller;

  @override
  State<CouponBuilderCard> createState() => _CouponBuilderCardState();
}

class _CouponBuilderCardState extends State<CouponBuilderCard> {
  final _code = TextEditingController();
  final _value = TextEditingController();
  final _minSpend = TextEditingController();
  final _totalLimit = TextEditingController();
  final _userLimit = TextEditingController();
  final _customCampaign = TextEditingController();
  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now().add(const Duration(days: 7));

  String _campaign = 'Pohela Boishakh';
  String _route = 'All Routes';
  String _coach = 'All Coaches';
  String _userRule = 'All Users';

  @override
  void dispose() {
    for (final c in [
      _code,
      _value,
      _minSpend,
      _totalLimit,
      _userLimit,
      _customCampaign,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _publish() {
    final published = widget.controller.publishCoupon(
      code: _code.text,
      campaign: _campaign == 'Custom' ? _customCampaign.text.trim() : _campaign,
      value: _value.text,
      minSpend: _minSpend.text,
      route: _route,
      coachClass: _coach,
      startTime: couponDateLabel(_start),
      endTime: couponDateLabel(_end),
      totalLimit: _totalLimit.text,
      userLimit: _userLimit.text,
      startDateTime: _start,
      endDateTime: _end,
    );
    if (published) {
      _code.clear();
      _customCampaign.clear();
    }
  }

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
          const Text(
            'Create New Coupon',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Coupon Information',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.amber,
            ),
          ),
          const SizedBox(height: 10),
          couponPair(
            couponInput('Coupon Code', _code, hint: 'POHELA2026'),
            couponInput('Discount Amount (\u09F3)', _value, number: true),
          ),
          const SizedBox(height: 12),
          CouponCampaignField(
            customName: _customCampaign,
            onCustomChanged: () => setState(() => _campaign = 'Custom'),
            onSuggestionSelected: (value) => setState(() => _campaign = value),
          ),
          const Divider(height: 28, color: AppColors.outlineVariant),
          const Text(
            'Eligibility & Conditions',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.amber,
            ),
          ),
          const SizedBox(height: 10),
          couponPair(
            couponInput('Min Spend (\u09F3)', _minSpend, number: true, hint: '0'),
            GetBuilder<AdminController>(
              builder: (admin) {
                final routes = [
                  'All Routes',
                  ...admin.buses.map((b) => b.route).where((r) => r.isNotEmpty).toSet(),
                ];
                final currentRoute = routes.contains(_route) ? _route : 'All Routes';
                return couponDropdown(
                  'Applicable Route',
                  currentRoute,
                  routes,
                  (v) => setState(() => _route = v),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          couponPair(
            couponDropdown('Coach Class', _coach, [
              'All Coaches',
              'AC',
              'Non AC',
              'AC Sleeper',
            ], (v) => setState(() => _coach = v)),
            couponDropdown('User Rule', _userRule, [
              'All Users',
              'First-Time Users Only',
            ], (v) => setState(() => _userRule = v)),
          ),
          CouponScheduleFields(
            start: _start,
            end: _end,
            onStartChanged: (value) => setState(() => _start = value),
            onEndChanged: (value) => setState(() => _end = value),
            totalLimit: _totalLimit,
            userLimit: _userLimit,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _publish,
              icon: const Icon(Icons.publish, size: 18),
              label: const Text('Publish Coupon'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: AppColors.text,
                padding: const EdgeInsets.symmetric(vertical: 14),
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
}
