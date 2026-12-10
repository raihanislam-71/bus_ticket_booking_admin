// ignore_for_file: deprecated_member_use

import 'package:bus_ticket_booking_admin/features/admin/models/bus_model.dart';
import 'package:bus_ticket_booking_admin/features/analytics/controllers/analytics_controller.dart';
import 'package:bus_ticket_booking_admin/features/analytics/models/analytics_data.dart';
import 'package:bus_ticket_booking_admin/features/analytics/models/analytics_helpers.dart';
import 'package:bus_ticket_booking_admin/features/analytics/views/coach_utilization_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  test('sorts today departures and removes trips after they leave', () {
    final buses = [
      _bus(name: 'Bus 1', route: 'Route 1', departure: '07:00'),
      _bus(name: 'Bus 2', route: 'Route 2', departure: '09:00'),
      _bus(name: 'Bus 3', route: 'Route 3', departure: '11:00'),
      _bus(name: 'Bus 4', route: 'Route 4', departure: '13:00'),
      _bus(name: 'Bus 5', route: 'Route 5', departure: '15:00'),
      _bus(name: 'Bus 6', route: 'Route 6', departure: '17:00'),
    ];

    final beforeFirstDeparture = buildCoachUtilization(
      buses,
      now: DateTime(2026, 1, 1, 5),
    );
    expect(
      beforeFirstDeparture.map((item) => item.route).toList(),
      ['Route 1', 'Route 2', 'Route 3', 'Route 4', 'Route 5'],
    );

    final afterFirstDeparture = buildCoachUtilization(
      buses,
      now: DateTime(2026, 1, 1, 7, 1),
    );
    expect(
      afterFirstDeparture.map((item) => item.route).toList(),
      ['Route 2', 'Route 3', 'Route 4', 'Route 5', 'Route 6'],
    );

    expect(
      buildCoachUtilization(buses, now: DateTime(2026, 1, 1, 17, 1))
          .map((item) => item.route)
          .toList(),
      ['Route 1', 'Route 2', 'Route 3', 'Route 4', 'Route 5'],
    );
  });

  testWidgets('fits five utilization rows without a vertical overflow', (
    tester,
  ) async {
    addTearDown(() {
      Get.reset();
      Get.testMode = false;
    });
    Get.testMode = true;
    final controller = Get.put(AnalyticsController());
    controller.utilization = List.generate(
      5,
      (index) => CoachUtilizationItem(
        'Bus $index',
        0,
        Colors.blue,
        route: 'Route $index',
        duration: '5h 00m',
      ),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 450,
              height: 336,
              child: const CoachUtilizationCard(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('0%'), findsNWidgets(5));
  });
}

BusModel _bus({
  required String name,
  required String route,
  required String departure,
}) => BusModel(
  name: name,
  route: route,
  departure: departure,
  fare: 100,
  seats: 40,
);
