// ignore_for_file: deprecated_member_use
import 'package:bus_ticket_booking_admin/features/admin/controllers/admin_controller.dart';
import 'package:bus_ticket_booking_admin/features/counter_admins/controllers/counter_admins_controller.dart';
import 'package:bus_ticket_booking_admin/features/counter_admins/models/counter_admin_model.dart';
import 'package:bus_ticket_booking_admin/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.put(
      CounterAdminsController()
        ..admins.add(
          CounterAdminModel(
            id: 'test_main',
            counterName: 'Main Admin',
            email: 'main@test.com',
            password: 'testpass',
          ),
        ),
    );
    Get.put(AdminController()..isLoggedIn = true);
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('admin can publish a new coach from the add bus screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1400);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const RaiBusAdminApp());
    await tester.pumpAndSettle();

    expect(find.text('Operations & Revenue Analytics'), findsOneWidget);
    await tester.tap(find.text('Add Bus'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Test Coach AC');
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('AC').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '750');
    await tester.tap(find.byType(TextField).at(3));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: find.byType(Dialog), matching: find.byType(TextField)),
      'Dhaka',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dhaka').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField).at(4));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: find.byType(Dialog), matching: find.byType(TextField)),
      'Chattogram',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chattogram').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('4').last);
    await tester.tap(find.text('4').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('+').first);
    await tester.pumpAndSettle();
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
      ('Live Fleet', 'Live Fleet & Counter POS'),
      ('Add Bus', 'Add New Bus & Details'),
      ('Routes & Fares', 'Active Routes Monitor'),
      ('Bookings', 'Bookings Management'),
      ('Payments', 'Payments & Receiving Control'),
      ('Coupons', 'Coupons & Festival Campaigns'),
      ('Reviews & Support', 'Reviews by Bus & Support Control'),
      ('Counter Admins', 'Main Admin Only'),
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

  testWidgets('main admin can add sub admin and sub admin cannot see Counter Admins', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    final admin = Get.find<AdminController>()..isLoggedIn = false;
    await tester.pumpWidget(const RaiBusAdminApp());
    await tester.pumpAndSettle();

    expect(find.text('Admin Portal Sign In'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).at(0),
      'main@test.com',
    );
    await tester.enterText(find.byType(TextField).at(1), 'testpass');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Counter Admins'), findsOneWidget);
    await tester.tap(find.text('Counter Admins'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Counter Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Add New Counter Admin'), findsOneWidget);
    final dialogFields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.at(0), 'Dhaka Counter #03');
    await tester.enterText(dialogFields.at(1), 'sub3@gmail.com');
    await tester.enterText(dialogFields.at(2), 'pass333');
    await tester.tap(find.text('Create & Save Counter Card'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    admin.logout();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'sub3@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'pass333');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Operations & Revenue Analytics'), findsOneWidget);
    expect(find.text('Counter Admins'), findsNothing);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
