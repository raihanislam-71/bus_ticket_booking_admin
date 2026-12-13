// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../controllers/coupons_controller.dart';
import '../models/coupon_model.dart';
import 'coupon_date_time_field.dart';
import 'coupon_builder_form.dart';

class CouponBuilderCard extends StatefulWidget {
  const CouponBuilderCard({
    super.key,
    required this.controller,
    this.editingCoupon,
  });

  final CouponsController controller;
  final CouponModel? editingCoupon;

  @override
  State<CouponBuilderCard> createState() => _CouponBuilderCardState();
}

class _CouponBuilderCardState extends State<CouponBuilderCard> {
  final _code = TextEditingController();
  final _value = TextEditingController();
  final _minSpend = TextEditingController();
  final _minSeats = TextEditingController();
  final _totalLimit = TextEditingController();
  final _userLimit = TextEditingController();
  final _campaignName = TextEditingController();
  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now().add(const Duration(days: 7));
  String _campaign = 'Pohela Boishakh';
  String _route = 'All Routes';
  String _coach = 'All Coaches';
  String _userRule = 'All Users';

  @override
  void initState() {
    super.initState();
    final coupon = widget.editingCoupon;
    if (coupon == null) return;
    _code.text = coupon.code;
    _value.text = coupon.discountValue.toString();
    _minSpend.text = coupon.minSpend.toString();
    _minSeats.text = coupon.minSeats.toString();
    _totalLimit.text = coupon.totalLimit.toString();
    _userLimit.text = coupon.userLimit.toString();
    _campaignName.text = coupon.campaign;
    _campaign = 'Custom';
    _route = coupon.route;
    _coach = coupon.coachClass;
    _userRule = coupon.userRule;
    _start = coupon.startDateTime ?? _start;
    _end = coupon.endDateTime ?? _end;
  }

  @override
  void dispose() {
    for (final field in [
      _code,
      _value,
      _minSpend,
      _minSeats,
      _totalLimit,
      _userLimit,
      _campaignName,
    ]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _publish() async {
    final isEditing = widget.editingCoupon != null;
    final saved = await widget.controller.publishCoupon(
      code: _code.text,
      campaign: _campaign == 'Custom' ? _campaignName.text.trim() : _campaign,
      value: _value.text,
      discountType: widget.editingCoupon?.discountType ?? 'fixed',
      minSpend: _minSpend.text,
      minSeats: _minSeats.text,
      route: _route,
      coachClass: _coach,
      userRule: _userRule,
      startTime: couponDateLabel(_start),
      endTime: couponDateLabel(_end),
      totalLimit: _totalLimit.text,
      userLimit: _userLimit.text,
      startDateTime: _start,
      endDateTime: _end,
    );
    if (saved && !isEditing) {
      _code.clear();
      _minSeats.clear();
      _campaignName.clear();
    }
  }

  @override
  Widget build(BuildContext context) => CouponBuilderForm(
    editingCoupon: widget.editingCoupon,
    code: _code,
    value: _value,
    minSpend: _minSpend,
    minSeats: _minSeats,
    totalLimit: _totalLimit,
    userLimit: _userLimit,
    campaignName: _campaignName,
    campaign: _campaign,
    route: _route,
    coach: _coach,
    userRule: _userRule,
    start: _start,
    end: _end,
    onCampaignChanged: () => setState(() => _campaign = 'Custom'),
    onCampaignSelected: (value) => setState(() => _campaign = value),
    onRouteChanged: (value) => setState(() => _route = value),
    onCoachChanged: (value) => setState(() => _coach = value),
    onUserRuleChanged: (value) => setState(() => _userRule = value),
    onStartChanged: (value) => setState(() => _start = value),
    onEndChanged: (value) => setState(() => _end = value),
    onPublish: _publish,
    onCancel: widget.controller.cancelCouponEdit,
  );
}
