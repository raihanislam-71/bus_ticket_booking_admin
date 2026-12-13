import 'package:bus_ticket_booking_admin/core/utils/bus_schedule_helper.dart';
import 'package:bus_ticket_booking_admin/features/analytics/controllers/analytics_controller.dart';
import 'package:bus_ticket_booking_admin/features/analytics/views/analytics_range_switcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  test('defaults to 7d and computes 7d and 1d growth against previous period', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 10);
    final yesterday = today.subtract(const Duration(days: 1));
    final eightDaysAgo = today.subtract(const Duration(days: 8));

    final controller = AnalyticsController();
    controller.recompute(
      buses: const [],
      bookings: [
        {
          'totalAmount': 1500,
          'seats': [1, 2, 3],
          'status': 'confirmed',
          'travelDate': BusScheduleHelper.formatStorageDate(today),
          'createdAt': today,
        },
        {
          'totalAmount': 1000,
          'seats': [1, 2],
          'status': 'confirmed',
          'travelDate': BusScheduleHelper.formatStorageDate(yesterday),
          'createdAt': today,
        },
        {
          'totalAmount': 500,
          'seats': [1],
          'status': 'confirmed',
          'travelDate': BusScheduleHelper.formatStorageDate(eightDaysAgo),
          'createdAt': today,
        },
      ],
      averageRating: 4.5,
    );

    // Default 7d: last 7 days (2500, 5 seats) vs previous 7 days (500, 1 seat) => +400.0%
    expect(controller.selectedRange, '7d');
    expect(controller.current.revenue, '৳2500');
    expect(controller.current.tickets, '5');
    expect(controller.current.revenueBadge, '+400.0%');
    expect(controller.current.ticketsBadge, '+400.0%');
    expect(controller.current.comparisonLabel, 'vs previous 7 days');

    // 1d (Today): today (1500, 3 seats) vs yesterday (1000, 2 seats) => +50.0%
    controller.setRange('1d');
    expect(controller.current.revenue, '৳1500');
    expect(controller.current.tickets, '3');
    expect(controller.current.revenueBadge, '+50.0%');
    expect(controller.current.ticketsBadge, '+50.0%');
    expect(controller.current.comparisonLabel, 'vs previous day');
  });

  testWidgets('range switcher shows Today, Last 7 Days, Last 30 Days', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AnalyticsRangeSwitcher(selected: '7d', onSelect: (_) {}),
        ),
      ),
    );

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Last 7 Days'), findsOneWidget);
    expect(find.text('Last 30 Days'), findsOneWidget);
    expect(find.text('90 Days'), findsNothing);
  });

  test('includes live bookings created today for future travelDate and caps corridors at 10', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 14);
    final tomorrow = today.add(const Duration(days: 1));
    final bookings = <Map<String, dynamic>>[
      for (int i = 1; i <= 12; i++)
        {
          'totalAmount': i * 500,
          'seats': [1],
          'status': 'confirmed',
          'route': 'Route $i',
          'paymentMethod': i.isEven ? 'bKash' : 'Nagad',
          'travelDate': BusScheduleHelper.formatStorageDate(tomorrow),
          'createdAt': today,
        },
    ];

    final controller = AnalyticsController();
    controller.recompute(
      buses: const [],
      bookings: bookings,
      averageRating: 4.0,
    );

    expect(controller.current.tickets, '12');
    expect(controller.current.revenue, '৳39000');
    expect(controller.current.dailyRevenue.last, 39000);
    expect(controller.paymentChannels.length, 2);
    expect(controller.corridors.length, 10);

    controller.setRange('1d');
    expect(controller.current.tickets, '12');
    expect(controller.current.revenue, '৳39000');
  });
}
