// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';
import '../models/coupon_model.dart';
import 'coupon_campaign_field.dart';
import 'coupon_form_fields.dart';
import 'coupon_schedule_fields.dart';

class CouponBuilderForm extends StatelessWidget {
  const CouponBuilderForm({
    super.key,
    required this.editingCoupon,
    required this.code,
    required this.value,
    required this.minSpend,
    required this.minSeats,
    required this.totalLimit,
    required this.userLimit,
    required this.campaignName,
    required this.campaign,
    required this.route,
    required this.coach,
    required this.userRule,
    required this.start,
    required this.end,
    required this.onCampaignChanged,
    required this.onCampaignSelected,
    required this.onRouteChanged,
    required this.onCoachChanged,
    required this.onUserRuleChanged,
    required this.onStartChanged,
    required this.onEndChanged,
    required this.onPublish,
    required this.onCancel,
  });

  final CouponModel? editingCoupon;
  final TextEditingController code;
  final TextEditingController value;
  final TextEditingController minSpend;
  final TextEditingController minSeats;
  final TextEditingController totalLimit;
  final TextEditingController userLimit;
  final TextEditingController campaignName;
  final String campaign;
  final String route;
  final String coach;
  final String userRule;
  final DateTime start;
  final DateTime end;
  final VoidCallback onCampaignChanged;
  final ValueChanged<String> onCampaignSelected;
  final ValueChanged<String> onRouteChanged;
  final ValueChanged<String> onCoachChanged;
  final ValueChanged<String> onUserRuleChanged;
  final ValueChanged<DateTime> onStartChanged;
  final ValueChanged<DateTime> onEndChanged;
  final VoidCallback onPublish;
  final VoidCallback onCancel;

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
        Text(
          editingCoupon == null ? 'Create New Coupon' : 'Edit Coupon',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 16),
        const CouponSectionLabel(text: 'Coupon Information'),
        const SizedBox(height: 10),
        couponPair(
          couponInput(
            'Coupon Code',
            code,
            hint: 'POHELA2026',
            readOnly: editingCoupon != null,
          ),
          couponInput(
            editingCoupon?.discountType == 'percent'
                ? 'Discount Percentage (%)'
                : 'Discount Amount (\u09F3)',
            value,
            number: true,
          ),
        ),
        const SizedBox(height: 12),
        CouponCampaignField(
          customName: campaignName,
          onCustomChanged: onCampaignChanged,
          onSuggestionSelected: onCampaignSelected,
        ),
        const Divider(height: 28, color: AppColors.outlineVariant),
        const CouponSectionLabel(text: 'Eligibility & Conditions'),
        const SizedBox(height: 10),
        couponPair(
          couponInput(
            'Min Spend (\u09F3)',
            minSpend,
            number: true,
            hint: '0 (Optional)',
          ),
          couponInput(
            'Min Seats',
            minSeats,
            number: true,
            hint: '0 (Optional)',
          ),
        ),
        const SizedBox(height: 10),
        couponPair(
          _routeDropdown(),
          couponDropdown('Coach Class', coach, _coachOptions(), onCoachChanged),
        ),
        const SizedBox(height: 10),
        couponDropdown('User Rule', userRule, _userRuleOptions(), onUserRuleChanged),
        CouponScheduleFields(
          start: start,
          end: end,
          onStartChanged: onStartChanged,
          onEndChanged: onEndChanged,
          totalLimit: totalLimit,
          userLimit: userLimit,
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onPublish,
            icon: Icon(editingCoupon == null ? Icons.publish : Icons.save),
            label: Text(
              editingCoupon == null ? 'Publish Coupon' : 'Save Changes',
            ),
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
        if (editingCoupon != null)
          Center(
            child: TextButton(
              onPressed: onCancel,
              child: const Text('Cancel editing'),
            ),
          ),
      ],
    ),
  );

  Widget _routeDropdown() => GetBuilder<AdminController>(
    builder: (admin) {
      final routes = <String>{
        'All Routes',
        ...admin.buses
            .map((bus) => bus.route)
            .where((route) => route.isNotEmpty),
        if (editingCoupon?.route.isNotEmpty == true) editingCoupon!.route,
      }.toList();
      final selected = routes.contains(route) ? route : 'All Routes';
      return couponDropdown(
        'Applicable Route',
        selected,
        routes,
        onRouteChanged,
      );
    },
  );

  List<String> _coachOptions() => [
    'All Coaches',
    'AC',
    'Non AC',
    'AC Sleeper',
    if (!const ['All Coaches', 'AC', 'Non AC', 'AC Sleeper'].contains(coach))
      coach,
  ];

  List<String> _userRuleOptions() => [
    'All Users',
    'First-Time Users Only',
    if (!const ['All Users', 'First-Time Users Only'].contains(userRule))
      userRule,
  ];
}
