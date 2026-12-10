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
          final redemptions = admin.rawBookings
              .where((b) => (b['couponCode'] as String?)?.isNotEmpty == true)
              .length;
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
                    coupons: c.coupons,
                    onToggleStatus: c.toggleStatus,
                    onDelete: c.deleteCoupon,
                  );
                  final builderCard = CouponBuilderCard(controller: c);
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
