// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';
import 'routes_header.dart';
import 'routes_widgets.dart';

class RoutesView extends StatelessWidget {
  const RoutesView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminController>(
      builder: (c) {
        final buses = c.buses
            .where(
              (b) => c.routeFilter == 'All Routes' || b.route == c.routeFilter,
            )
            .toList();
        final routes = [
          'All Routes',
          ...c.buses.map((bus) => bus.route).toSet(),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RoutesHeader(
              routes: routes,
              selected: c.routeFilter,
              onSelect: c.filterRoutes,
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 720) {
                    return Column(
                      children: [
                        for (int i = 0; i < buses.length; i++)
                          MobileRouteRow(
                            bus: buses[i],
                            showBorder: i < buses.length - 1,
                          ),
                      ],
                    );
                  }
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth < 740
                            ? 740
                            : constraints.maxWidth,
                      ),
                      child: DataTable(
                        headingRowHeight: 44,
                        dataRowMinHeight: 56,
                        dataRowMaxHeight: 60,
                        headingRowColor: WidgetStateProperty.all(
                          AppColors.surface,
                        ),
                        columns: const [
                          DataColumn(label: RouteTableHeader('ACTIVE ROUTE')),
                          DataColumn(label: RouteTableHeader('ACTIVE COACH')),
                          DataColumn(label: RouteTableHeader('DEPARTURE')),
                          DataColumn(label: RouteTableHeader('SEATS SOLD')),
                          DataColumn(label: RouteTableHeader('STATUS')),
                          DataColumn(
                            label: RouteTableHeader('FARE'),
                            numeric: true,
                          ),
                        ],
                        rows: [
                          for (final b in buses)
                            DataRow(
                              cells: [
                                DataCell(
                                  Text(
                                    b.route,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.text,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    b.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.text,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    b.departure,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.muted,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    '${b.booked} / ${b.seats}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.text,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                                const DataCell(ActiveBusPill()),
                                DataCell(
                                  Text(
                                    '\u09F3${b.fare}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.amber,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
