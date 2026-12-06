import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/payments_controller.dart';
import '../models/payment_models.dart';
import 'gateway_add_form.dart';
import 'gateway_tile.dart';

class CardGatewaySection extends StatelessWidget {
  const CardGatewaySection({super.key, required this.controller});

  final PaymentsController controller;

  @override
  Widget build(BuildContext context) {
    final gateways = controller.gateways;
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
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Card & Bank Payment Options',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Configure supported debit/credit card networks and bank gateways shown at passenger checkout.',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 18),
          GatewayAddForm(controller: controller),
          const Divider(height: 32, color: AppColors.outlineVariant),
          LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth < 680
                ? Column(
                    children: [
                      for (int i = 0; i < gateways.length; i++) ...[
                        _gatewayTile(controller, gateways[i]),
                        if (i < gateways.length - 1) const SizedBox(height: 12),
                      ],
                    ],
                  )
                : Column(
                    children: [
                      for (int i = 0; i < gateways.length; i += 2) ...[
                        Row(
                          children: [
                            Expanded(
                              child: _gatewayTile(controller, gateways[i]),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: i + 1 < gateways.length
                                  ? _gatewayTile(controller, gateways[i + 1])
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                        if (i + 2 < gateways.length) const SizedBox(height: 14),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _gatewayTile(
    PaymentsController controller,
    CardGatewayModel gateway,
  ) => GatewayTile(
    gateway: gateway,
    onToggle: () => controller.toggleGateway(gateway),
    onDelete: () => controller.deleteGateway(gateway),
  );
}
