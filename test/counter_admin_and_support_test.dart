// ignore_for_file: deprecated_member_use
import 'package:bus_ticket_booking_admin/features/counter_admins/controllers/counter_admins_controller.dart';
import 'package:bus_ticket_booking_admin/features/counter_admins/models/counter_admin_model.dart';
import 'package:bus_ticket_booking_admin/features/counter_admins/views/add_counter_admin_dialog.dart';
import 'package:bus_ticket_booking_admin/features/counter_admins/views/counter_admin_card.dart';
import 'package:bus_ticket_booking_admin/features/support/controllers/support_controller.dart';
import 'package:bus_ticket_booking_admin/features/support/views/support_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
  });

  testWidgets('CounterAdminCard toggles password visibility and switch state', (
    tester,
  ) async {
    final model = CounterAdminModel(
      id: 'c1',
      counterName: 'Dhaka Counter #01',
      email: 'c1@raibus.com',
      password: 'secret123',
      phoneNumber: '01711223344',
      isActive: true,
    );
    var toggled = false;
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: CounterAdminCard(
            admin: model,
            onToggleActive: () => toggled = true,
            onDelete: () {},
          ),
        ),
      ),
    );

    final passField = find.byKey(const ValueKey('counter_admin_password_field'));
    expect(tester.widget<TextField>(passField).obscureText, isTrue);

    await tester.tap(find.byIcon(Icons.visibility));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(passField).obscureText, isFalse);

    await tester.tap(find.byIcon(Icons.visibility_off));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(passField).obscureText, isTrue);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(toggled, isTrue);
  });

  testWidgets('AddCounterAdminDialog limits phone number to 11 digits', (
    tester,
  ) async {
    final controller = Get.put(CounterAdminsController());
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(body: AddCounterAdminDialog(controller: controller)),
      ),
    );

    final phoneField = find.byType(TextField).at(2);
    await tester.enterText(phoneField, '017112233445566');
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(phoneField).controller!.text,
      '01711223344',
    );
  });

  testWidgets(
    'SupportView reflects counter add, switch off, and delete',
    (tester) async {
      final supportCtrl = Get.put(SupportController());
      final counterCtrl = Get.put(CounterAdminsController());

      await counterCtrl.addCounterAdmin(
        counterName: 'Sylhet Counter',
        email: 'sylhet@raibus.com',
        password: 'pass123',
        phoneNumber: '01712345678',
      );
      expect(supportCtrl.cards.length, 1);
      expect(supportCtrl.cards.first.counterName, 'Sylhet Counter');

      await tester.pumpWidget(const GetMaterialApp(home: Scaffold(body: SupportView())));
      await tester.pumpAndSettle();
      expect(find.text('Sylhet Counter'), findsOneWidget);
      expect(find.text('01712345678'), findsOneWidget);

      await counterCtrl.toggleActive(counterCtrl.admins.first);
      await tester.pumpAndSettle();
      expect(find.text('Sylhet Counter'), findsNothing);

      await counterCtrl.toggleActive(counterCtrl.admins.first);
      await tester.pumpAndSettle();
      expect(find.text('Sylhet Counter'), findsOneWidget);

      await counterCtrl.deleteCounterAdmin(counterCtrl.admins.first);
      await tester.pumpAndSettle();
      expect(counterCtrl.admins, isEmpty);
      expect(find.text('Sylhet Counter'), findsNothing);
    },
  );
}
