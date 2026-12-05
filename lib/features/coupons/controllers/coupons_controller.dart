// ignore_for_file: deprecated_member_use
import 'package:get/get.dart';

import '../models/coupon_model.dart';

class CouponsController extends GetxController {
  final List<CouponModel> coupons = [
    CouponModel(
      code: 'EID2026',
      campaign: 'Eid-ul-Fitr',
      discountLabel: '20% Off \u00B7 Max \u09F3200',
      usageLabel: '342 / 500 used',
      conditionsLabel:
          'Min Spend \u09F3800 \u00B7 AC Coaches \u00B7 1 per user \u00B7 Dec 01, 00:00 \u2192 Dec 15, 23:59',
      status: 'Active',
      isAmberBadge: true,
    ),
    CouponModel(
      code: 'FIRSTTRIP',
      campaign: 'New User',
      discountLabel: '\u09F3100 Flat Discount',
      usageLabel: '618 / 1000 used',
      conditionsLabel:
          'First Booking Only \u00B7 All Routes \u00B7 1 per user \u00B7 Dec 01, 00:00 \u2192 Dec 31, 23:59',
      status: 'Active',
      isAmberBadge: false,
    ),
    CouponModel(
      code: 'WINTER150',
      campaign: 'Winter Festival',
      discountLabel: '\u09F3150 Flat Discount',
      usageLabel: '210 / 300 used',
      conditionsLabel:
          'Min Spend \u09F3600 \u00B7 Dhaka \u2192 Cox\'s Bazar \u00B7 2 per user \u00B7 Dec 02, 08:00 \u2192 Dec 20, 23:59',
      status: 'Active',
      isAmberBadge: true,
    ),
    CouponModel(
      code: 'VICTORY16',
      campaign: 'Victory Day',
      discountLabel: '16% Off \u00B7 Max \u09F3250',
      usageLabel: '0 / 400 used',
      conditionsLabel:
          'Min Spend \u09F3700 \u00B7 All Routes \u00B7 1 per user \u00B7 Dec 16, 00:00 \u2192 Dec 18, 23:59',
      status: 'Scheduled',
      isAmberBadge: false,
    ),
  ];

  int get activeCount => coupons.where((c) => c.status == 'Active').length;

  void toggleStatus(CouponModel coupon) {
    coupon.status = coupon.status == 'Active' ? 'Paused' : 'Active';
    update();
  }

  void publishCoupon({
    required String code,
    required String campaign,
    required String discountType,
    required String value,
    required String maxCap,
    required String minSpend,
    required String route,
    required String coachClass,
    required String startTime,
    required String endTime,
    required String totalLimit,
    required String userLimit,
  }) {
    final cleanCode = code.trim().toUpperCase();
    final cleanVal = value.trim();
    if (cleanCode.isEmpty || cleanVal.isEmpty) {
      Get.snackbar('Coupon code required', 'Enter code and discount value.');
      return;
    }
    final isPercent = discountType.startsWith('Percent');
    final discountText = isPercent
        ? '$cleanVal% Off \u00B7 Max \u09F3${maxCap.trim().isEmpty ? '200' : maxCap.trim()}'
        : '\u09F3$cleanVal Flat Discount';
    final min = minSpend.trim().isEmpty ? '0' : minSpend.trim();
    final total = totalLimit.trim().isEmpty ? '500' : totalLimit.trim();
    final perUser = userLimit.trim().isEmpty ? '1' : userLimit.trim();
    final scope = coachClass == 'All Coaches' ? route : coachClass;

    coupons.insert(
      0,
      CouponModel(
        code: cleanCode,
        campaign: campaign,
        discountLabel: discountText,
        usageLabel: '0 / $total used',
        conditionsLabel:
            'Min Spend \u09F3$min \u00B7 $scope \u00B7 $perUser per user \u00B7 $startTime \u2192 $endTime',
        status: 'Active',
        isAmberBadge: coupons.length.isEven,
      ),
    );
    update();
    Get.snackbar('Coupon published', '$cleanCode is now live.');
  }
}
