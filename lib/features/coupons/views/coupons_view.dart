// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../admin/controllers/admin_controller.dart';
import '../controllers/coupons_controller.dart';
import 'coupon_builder_card.dart';
import 'coupon_kpi_row.dart';
import 'coupon_list_card.dart';

class CouponsView extends StatelessWidget {
  const CouponsView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<CouponsController>()) {
      Get.put(CouponsController());
    }
    return GetBuilder<CouponsController>(
      autoRemove: false,
      builder: (c) => GetBuilder<AdminController>(
        autoRemove: false,
        builder: (admin) {
          final usageByCode = <String, int>{};
          for (final b in admin.rawBookings) {
            if ((b['status'] as String?)?.toLowerCase() == 'cancelled') continue;
            final code = (b['couponCode'] as String?)?.trim().toUpperCase() ?? '';
            if (code.isNotEmpty) {
              usageByCode[code] = (usageByCode[code] ?? 0) + 1;
            }
          }
          final couponsWithUsage = c.coupons.map((coupon) {
            final liveUsed = usageByCode[coupon.code.trim().toUpperCase()] ?? 0;
            return liveUsed > coupon.usedCount
                ? coupon.withUsedCount(liveUsed)
                : coupon;
          }).toList();
          final redemptions = usageByCode.values.fold<int>(0, (a, b) => a + b);
          final discountTotal = admin.rawBookings.fold<int>(
            0,
            (sum, b) => sum + ((b['discountAmount'] as num?)?.toInt() ?? 0),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CouponsHeaderAndKpis(
                activeCount: c.activeCount,
                totalRedemptions: redemptions,
                discountRedeemed: discountTotal,
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final listCard = CouponListCard(
                    coupons: couponsWithUsage,
                    onToggleStatus: c.toggleStatus,
                    onEdit: c.editCoupon,
                    onDelete: c.deleteCoupon,
                  );
                  final builderCard = CouponBuilderCard(
                    key: ValueKey(c.editingCoupon?.code ?? 'new-coupon'),
                    controller: c,
                    editingCoupon: c.editingCoupon,
                  );
                  if (constraints.maxWidth < 1020) {
                    return Column(
                      children: [
                        listCard,
                        const SizedBox(height: 18),
                        builderCard,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: listCard),
                      const SizedBox(width: 20),
                      Expanded(flex: 5, child: builderCard),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
