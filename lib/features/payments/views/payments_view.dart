// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';
import '../controllers/payments_controller.dart';
import 'card_gateway_section.dart';
import 'mfs_wallet_card.dart';
import 'payments_header.dart';

class PaymentsView extends StatelessWidget {
  const PaymentsView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<PaymentsController>()) {
      Get.put(PaymentsController());
    }
    return GetBuilder<PaymentsController>(
      builder: (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PaymentsHeader(
            onManageCoupons: () => Get.find<AdminController>().go('coupons'),
          ),
          if (c.syncMessage != null) ...[
            const SizedBox(height: 16),
            PaymentsSyncBanner(message: c.syncMessage!),
          ],
          const SizedBox(height: 22),
          const Wrap(
            alignment: WrapAlignment.spaceBetween,
            runAlignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                'Mobile Banking (MFS) Receiving Numbers',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              Text(
                'User app bookings route directly to these numbers',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 780) {
                return Column(
                  children: [
                    for (int i = 0; i < c.wallets.length; i++) ...[
                      MfsWalletCard(
                        wallet: c.wallets[i],
                        onToggle: () => c.toggleWallet(c.wallets[i]),
                        onSave: (number, type) =>
                            c.saveWallet(c.wallets[i], number, type),
                      ),
                      if (i < c.wallets.length - 1) const SizedBox(height: 14),
                    ],
                  ],
                );
              }
              return Column(
                children: [
                  for (int i = 0; i < c.wallets.length; i += 2) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: MfsWalletCard(
                            wallet: c.wallets[i],
                            onToggle: () => c.toggleWallet(c.wallets[i]),
                            onSave: (number, type) =>
                                c.saveWallet(c.wallets[i], number, type),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: i + 1 < c.wallets.length
                              ? MfsWalletCard(
                                  wallet: c.wallets[i + 1],
                                  onToggle: () =>
                                      c.toggleWallet(c.wallets[i + 1]),
                                  onSave: (number, type) =>
                                      c.saveWallet(c.wallets[i + 1], number, type),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                    if (i + 2 < c.wallets.length) const SizedBox(height: 16),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          CardGatewaySection(controller: c),
        ],
      ),
    );
  }
}
