// ignore_for_file: deprecated_member_use
import 'package:bus_ticket_booking_admin/features/admin/controllers/admin_controller.dart';
import 'package:bus_ticket_booking_admin/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.put(AdminController());
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('admin can publish a new coach from the add bus screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const RaiBusAdminApp());
    await tester.pumpAndSettle();

    expect(find.text('Operations & Revenue Analytics'), findsOneWidget);
    await tester.tap(find.text('Add Bus'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(1), 'Test Coach AC');
    await tester.ensureVisible(find.text('Create & Publish Bus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create & Publish Bus'));
    await tester.pumpAndSettle();

    expect(
      Get.find<AdminController>().buses.any(
        (bus) => bus.name == 'Test Coach AC',
      ),
      isTrue,
    );
    expect(find.text('Test Coach AC'), findsWidgets);
    expect(Get.find<AdminController>().page, 'fleet');
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('all admin sections open on desktop', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const RaiBusAdminApp());
    await tester.pumpAndSettle();
    const sections = [
      ('Live Fleet', 'Live Fleet & Seat Status'),
      ('Add Bus', 'Add New Bus & Details'),
      ('Routes & Fares', 'Active Routes Monitor'),
      ('Bookings', 'Bookings Management'),
      ('Counter Ticket', 'Counter Ticket Booking'),
      ('Payments', 'Payments & Receiving Control'),
      ('Coupons', 'Coupons & Festival Campaigns'),
      ('Reviews & Support', 'Reviews & App Support'),
    ];
    for (final section in sections) {
      await tester.tap(find.text(section.$1).first);
      await tester.pumpAndSettle();
      expect(find.text(section.$2), findsOneWidget);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('mobile layout opens the navigation drawer', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const RaiBusAdminApp());
    await tester.pumpAndSettle();
    expect(find.text('Operations & Revenue Analytics'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bookings').first);
    await tester.pumpAndSettle();
    expect(find.text('Bookings Management'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
