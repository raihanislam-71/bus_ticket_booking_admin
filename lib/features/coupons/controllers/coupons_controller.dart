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
  CouponModel? editingCoupon;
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
        ..addAll(docs.map(CouponModel.fromFirestore));
      _refreshCouponStatuses();
    }, onError: (e) => debugPrint('Coupons stream error: $e'));
  }

  void stopSync() {
    _sub?.cancel();
    coupons.clear();
    update();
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

  void editCoupon(CouponModel coupon) {
    editingCoupon = coupon;
    update();
  }

  void cancelCouponEdit() {
    editingCoupon = null;
    update();
  }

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

  Future<bool> publishCoupon({
    required String code,
    required String campaign,
    required String value,
    required String discountType,
    required String minSpend,
    String minSeats = '0',
    required String route,
    required String coachClass,
    required String startTime,
    required String endTime,
    required String totalLimit,
    required String userLimit,
    required String userRule,
    required DateTime startDateTime,
    required DateTime endDateTime,
  }) async {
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
    final min = (int.tryParse(minSpend.trim()) ?? 0).clamp(0, 9999999);
    final minSeatCount = (int.tryParse(minSeats.trim()) ?? 0).clamp(0, 999);
    final total = int.tryParse(totalLimit.trim()) ?? 500;
    final perUser = int.tryParse(userLimit.trim()) ?? 1;
    final scope = coachClass == 'All Coaches' ? route : '$route · $coachClass';
    final minParts = <String>[
      if (minSeatCount > 0) 'Min $minSeatCount Seats',
      if (min > 0) 'Min Spend ৳$min',
    ];
    final minRule = minParts.isEmpty ? 'No Min Condition' : minParts.join(' · ');
    final editing = editingCoupon;
    final now = DateTime.now();
    final status = now.isBefore(startDateTime)
        ? 'Scheduled'
        : now.isAfter(endDateTime)
        ? 'Expired'
        : editing?.status == 'Paused'
        ? 'Paused'
        : 'Active';

    final couponCode = editing?.code ?? cleanCode;
    final data = {
      'code': cleanCode,
      'campaign': campaign.trim(),
      'discountType': discountType,
      'discountValue': cleanVal,
      'minSpend': min,
      'minSeats': minSeatCount,
      'route': route,
      'coachClass': coachClass,
      'userRule': userRule,
      'totalLimit': total,
      'usedCount': editing?.usedCount ?? 0,
      'userLimit': perUser,
      'conditionsLabel':
          '$minRule · $scope · $userRule · $perUser per user · $startTime → $endTime',
      'status': status,
      'isActive': status == 'Active',
      'isAmberBadge': editing?.isAmberBadge ?? coupons.length.isEven,
      'startDateTime': Timestamp.fromDate(startDateTime),
      'endDateTime': Timestamp.fromDate(endDateTime),
      'expiresAt': Timestamp.fromDate(endDateTime),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (editing == null) {
      data['createdAt'] = FieldValue.serverTimestamp();
      await _service.saveCoupon(couponCode, data);
    } else {
      await _service.updateCoupon(couponCode, data);
      editingCoupon = null;
      update();
    }
    Get.snackbar(
      editing == null ? 'Coupon published' : 'Coupon updated',
      '$couponCode synced to Firebase.',
    );
    return true;
  }
}
