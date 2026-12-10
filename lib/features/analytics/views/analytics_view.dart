// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/analytics_controller.dart';
import 'analytics_header.dart';
import 'analytics_kpi_row.dart';
import 'coach_utilization_card.dart';
import 'corridor_volume_card.dart';
import 'payment_channels_card.dart';
import 'revenue_velocity_chart.dart';

class AnalyticsView extends StatelessWidget {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AnalyticsController>()) {
      Get.put(AnalyticsController());
    }
    return GetBuilder<AnalyticsController>(
      autoRemove: false,
      builder: (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnalyticsHeader(controller: c),
          const SizedBox(height: 24),
          AnalyticsKpiRow(data: c.current),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 980) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 8,
                        child: RevenueVelocityCard(controller: c),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(flex: 4, child: PaymentChannelsCard()),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  RevenueVelocityCard(controller: c),
                  const SizedBox(height: 16),
                  const PaymentChannelsCard(),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 980) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: const [
                      Expanded(flex: 7, child: CorridorVolumeCard()),
                      SizedBox(width: 16),
                      Expanded(flex: 5, child: CoachUtilizationCard()),
                    ],
                  ),
                );
              }
              return const Column(
                children: [
                  CorridorVolumeCard(),
                  SizedBox(height: 16),
                  CoachUtilizationCard(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
