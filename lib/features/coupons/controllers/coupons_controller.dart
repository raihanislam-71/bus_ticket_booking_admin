// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/services/admin_config_firestore_service.dart';
import '../models/coupon_model.dart';

class CouponsController extends GetxController {
  final AdminConfigFirestoreService _service = AdminConfigFirestoreService();
  final List<CouponModel> coupons = [];
  StreamSubscription<List<Map<String, dynamic>>>? _sub;
  Timer? _statusTimer;

  @override
  void onInit() {
    super.onInit();
    if (!Get.testMode) {
      _statusTimer = Timer.periodic(
        const Duration(minutes: 1),
        (_) => _refreshCouponStatuses(),
      );
    }
  }

  void startSync() {
    _sub?.cancel();
    _sub = _service.watchCoupons().listen((docs) {
      coupons
        ..clear()
        ..addAll(docs.map(_mapCoupon));
      _refreshCouponStatuses();
    }, onError: (e) => debugPrint('Coupons stream error: $e'));
  }

  void stopSync() {
    _sub?.cancel();
    coupons.clear();
    update();
  }

  CouponModel _mapCoupon(Map<String, dynamic> d) {
    final code = (d['code'] as String?) ?? (d['docId'] as String?) ?? '';
    final campaign = (d['campaign'] as String?) ?? 'Campaign';
    final discountType = (d['discountType'] as String?) ?? 'fixed';
    final discountValue = (d['discountValue'] as num?)?.toInt() ?? 0;
    final used = (d['usedCount'] as num?)?.toInt() ?? 0;
    final total = (d['totalLimit'] as num?)?.toInt() ?? 500;
    final startTs = d['startDateTime'];
    final endTs = d['endDateTime'] ?? d['expiresAt'];
    final start = startTs is Timestamp ? startTs.toDate() : null;
    final end = endTs is Timestamp ? endTs.toDate() : null;
    final status =
        (d['status'] as String?) ??
        ((d['isActive'] as bool?) == false ? 'Paused' : 'Active');
    final discountLabel = discountType == 'percent'
        ? '$discountValue% Off'
        : '৳$discountValue Flat Discount';
    final conditions = (d['conditionsLabel'] as String?) ?? 'All Routes';

    return CouponModel(
      code: code,
      campaign: campaign,
      discountLabel: discountLabel,
      usageLabel: '$used / $total used',
      conditionsLabel: conditions,
      status: status,
      isAmberBadge: (d['isAmberBadge'] as bool?) ?? true,
      startDateTime: start,
      endDateTime: end,
    );
  }

  @override
  void onClose() {
    _statusTimer?.cancel();
    _sub?.cancel();
    super.onClose();
  }

  void _refreshCouponStatuses() {
    final now = DateTime.now();
    for (final coupon in coupons) {
      if (coupon.endDateTime != null && now.isAfter(coupon.endDateTime!)) {
        coupon.status = 'Expired';
      } else if (coupon.status != 'Paused') {
        coupon.status =
            coupon.startDateTime != null && now.isBefore(coupon.startDateTime!)
            ? 'Scheduled'
            : 'Active';
      }
    }
    update();
  }

  int get activeCount => coupons.where((c) => c.status == 'Active').length;

  Future<void> toggleStatus(CouponModel coupon) async {
    if (coupon.status == 'Expired') return;
    final now = DateTime.now();
    final String nextStatus;
    if (coupon.status == 'Paused') {
      nextStatus =
          coupon.startDateTime != null && now.isBefore(coupon.startDateTime!)
          ? 'Scheduled'
          : 'Active';
    } else {
      nextStatus = 'Paused';
    }
    await _service.updateCouponStatus(
      coupon.code,
      status: nextStatus,
      isActive: nextStatus == 'Active',
    );
  }

  Future<void> deleteCoupon(CouponModel coupon) async {
    await _service.deleteCoupon(coupon.code);
  }

  bool publishCoupon({
    required String code,
    required String campaign,
    required String value,
    required String minSpend,
    required String route,
    required String coachClass,
    required String startTime,
    required String endTime,
    required String totalLimit,
    required String userLimit,
    required DateTime startDateTime,
    required DateTime endDateTime,
  }) {
    final cleanCode = code.trim().toUpperCase();
    final cleanVal = int.tryParse(value.trim());
    if (cleanCode.isEmpty || cleanVal == null || campaign.trim().isEmpty) {
      Get.snackbar(
        'Required fields missing',
        'Enter a code, campaign name, and numeric discount value.',
      );
      return false;
    }
    if (!endDateTime.isAfter(startDateTime)) {
      Get.snackbar('Invalid schedule', 'End time must be after start time.');
      return false;
    }
    final min = int.tryParse(minSpend.trim()) ?? 0;
    final total = int.tryParse(totalLimit.trim()) ?? 500;
    final perUser = int.tryParse(userLimit.trim()) ?? 1;
    final scope = coachClass == 'All Coaches' ? route : '$route · $coachClass';
    final now = DateTime.now();
    final status = now.isBefore(startDateTime)
        ? 'Scheduled'
        : now.isAfter(endDateTime)
        ? 'Expired'
        : 'Active';

    _service.saveCoupon(cleanCode, {
      'code': cleanCode,
      'campaign': campaign.trim(),
      'discountType': 'fixed',
      'discountValue': cleanVal,
      'minSpend': min,
      'route': route,
      'coachClass': coachClass,
      'totalLimit': total,
      'usedCount': 0,
      'userLimit': perUser,
      'conditionsLabel':
          'Min Spend ৳$min · $scope · $perUser per user · $startTime → $endTime',
      'status': status,
      'isActive': status == 'Active',
      'isAmberBadge': coupons.length.isEven,
      'startDateTime': Timestamp.fromDate(startDateTime),
      'endDateTime': Timestamp.fromDate(endDateTime),
      'expiresAt': Timestamp.fromDate(endDateTime),
      'createdAt': FieldValue.serverTimestamp(),
    });
    Get.snackbar('Coupon published', '$cleanCode synced to Firebase.');
    return true;
  }
}
