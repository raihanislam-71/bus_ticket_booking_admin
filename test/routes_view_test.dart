// ignore_for_file: deprecated_member_use

import 'package:bus_ticket_booking_admin/core/utils/bus_schedule_helper.dart';
import 'package:bus_ticket_booking_admin/features/admin/controllers/admin_controller.dart';
import 'package:bus_ticket_booking_admin/features/admin/models/bus_model.dart';
import 'package:bus_ticket_booking_admin/features/routes/views/routes_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets('route monitor shows trips ordered by date and start time', (
    tester,
  ) async {
    Get.testMode = true;
    addTearDown(() {
      Get.reset();
      Get.testMode = false;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;

    final controller = Get.put(AdminController());
    final today = DateTime.now();
    final firstDate = BusScheduleHelper.formatStorageDate(
      DateTime(today.year, today.month, today.day + 1),
    );
    final secondDate = BusScheduleHelper.formatStorageDate(
      DateTime(today.year, today.month, today.day + 2),
    );
    controller.buses.addAll([
      _bus(
        name: 'Bus name should not appear',
        route: 'Route Late',
        date: firstDate,
        departure: '11:00 AM',
        arrival: '1:00 PM',
      ),
      _bus(
        name: 'Another bus name',
        route: 'Route Next Day',
        date: secondDate,
        departure: '6:00 AM',
        arrival: '8:00 AM',
      ),
      _bus(
        name: 'Yet another bus name',
        route: 'Route Early',
        date: firstDate,
        departure: '7:00 AM',
        arrival: '9:00 AM',
      ),
    ]);

    await tester.pumpWidget(GetMaterialApp(home: Scaffold(body: RoutesView())));
    await tester.pumpAndSettle();

    expect(find.text('ACTIVE COACH'), findsNothing);
    expect(find.text('START & END TIME'), findsOneWidget);
    expect(find.text('DATE'), findsOneWidget);
    expect(find.text('Bus name should not appear'), findsNothing);
    expect(find.text('7:00 AM \u2013 9:00 AM'), findsOneWidget);

    final earlyTop = tester.getTopLeft(find.text('Route Early')).dy;
    final lateTop = tester.getTopLeft(find.text('Route Late')).dy;
    final nextDayTop = tester.getTopLeft(find.text('Route Next Day')).dy;
    expect(earlyTop, lessThan(lateTop));
    expect(lateTop, lessThan(nextDayTop));
  });
}

BusModel _bus({
  required String name,
  required String route,
  required String date,
  required String departure,
  required String arrival,
}) => BusModel(
  name: name,
  route: route,
  departure: departure,
  arrival: arrival,
  fare: 500,
  seats: 32,
  scheduleStartDate: date,
);
