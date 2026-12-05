// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/coupons_controller.dart';

class CouponBuilderCard extends StatefulWidget {
  const CouponBuilderCard({super.key, required this.controller});

  final CouponsController controller;

  @override
  State<CouponBuilderCard> createState() => _CouponBuilderCardState();
}

class _CouponBuilderCardState extends State<CouponBuilderCard> {
  final _code = TextEditingController();
  final _value = TextEditingController(text: '150');
  final _maxCap = TextEditingController(text: '250');
  final _minSpend = TextEditingController(text: '700');
  final _start = TextEditingController(text: '2026-12-03 09:00');
  final _end = TextEditingController(text: '2026-12-20 23:59');
  final _totalLimit = TextEditingController(text: '500');
  final _userLimit = TextEditingController(text: '1');

  String _campaign = 'Eid-ul-Fitr';
  String _type = 'Flat (\u09F3)';
  String _route = 'All Routes';
  String _coach = 'All Coaches';
  String _userRule = 'All Users';

  @override
  void dispose() {
    for (final c in [_code, _value, _maxCap, _minSpend, _start, _end, _totalLimit, _userLimit]) {
      c.dispose();
    }
    super.dispose();
  }

  void _publish() {
    widget.controller.publishCoupon(
      code: _code.text,
      campaign: _campaign,
      discountType: _type,
      value: _value.text,
      maxCap: _maxCap.text,
      minSpend: _minSpend.text,
      route: _route,
      coachClass: _coach,
      startTime: _start.text,
      endTime: _end.text,
      totalLimit: _totalLimit.text,
      userLimit: _userLimit.text,
    );
    _code.clear();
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
          const Text('Create New Coupon', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.text)),
          const SizedBox(height: 16),
          _pair(
            _input('Coupon Code', _code, hint: 'POHELA2026'),
            _dropdown('Festival / Campaign', _campaign, ['Eid-ul-Fitr', 'Eid-ul-Azha', 'Pohela Boishakh', 'Winter Festival', 'Victory Day', 'Flash Sale', 'New User'], (v) => setState(() => _campaign = v)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _dropdown('Discount Type', _type, ['Flat (\u09F3)', 'Percent (%)'], (v) => setState(() => _type = v))),
              const SizedBox(width: 8),
              Expanded(child: _input('Value', _value, number: true)),
              const SizedBox(width: 8),
              Expanded(child: _input('Max Cap (\u09F3)', _maxCap, number: true)),
            ],
          ),
          const Divider(height: 28, color: AppColors.outlineVariant),
          const Text('Eligibility & Conditions', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.amber)),
          const SizedBox(height: 10),
          _pair(
            _input('Min Spend (\u09F3)', _minSpend, number: true),
            _dropdown('Applicable Route', _route, ['All Routes', 'Dhaka \u2192 Chittagong', "Dhaka \u2192 Cox's Bazar", 'Dhaka \u2192 Sylhet'], (v) => setState(() => _route = v)),
          ),
          const SizedBox(height: 10),
          _pair(
            _dropdown('Coach Class', _coach, ['All Coaches', 'AC Only', 'AC Sleeper Only'], (v) => setState(() => _coach = v)),
            _dropdown('User Rule', _userRule, ['All Users', 'First-Time Users Only'], (v) => setState(() => _userRule = v)),
          ),
          const Divider(height: 28, color: AppColors.outlineVariant),
          const Text('Schedule & Usage Limits', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.amber)),
          const SizedBox(height: 10),
          _pair(_input('Start Time', _start), _input('End Time', _end)),
          const SizedBox(height: 10),
          _pair(_input('Total Coupon Limit', _totalLimit, number: true), _input('Limit Per User', _userLimit, number: true)),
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
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pair(Widget left, Widget right) => Row(
    children: [Expanded(child: left), const SizedBox(width: 10), Expanded(child: right)],
  );

  Widget _input(String label, TextEditingController ctrl, {String? hint, bool number = false}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted), overflow: TextOverflow.ellipsis),
      const SizedBox(height: 5),
      TextField(controller: ctrl, keyboardType: number ? TextInputType.number : null, style: const TextStyle(fontSize: 13, color: AppColors.text), decoration: _deco(hint: hint)),
    ],
  );

  Widget _dropdown(String label, String value, List<String> items, ValueChanged<String> onChanged) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted), overflow: TextOverflow.ellipsis),
      const SizedBox(height: 5),
      DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        items: items.map((x) => DropdownMenuItem(value: x, child: Text(x, overflow: TextOverflow.ellipsis))).toList(),
        onChanged: (v) => onChanged(v ?? value),
        decoration: _deco(),
      ),
    ],
  );

  InputDecoration _deco({String? hint}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.outline),
    filled: true,
    fillColor: AppColors.surface,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.outlineVariant)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.outlineVariant)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.blue)),
  );
}
