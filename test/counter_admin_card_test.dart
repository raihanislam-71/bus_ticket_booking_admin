import 'package:bus_ticket_booking_admin/features/counter_admins/models/counter_admin_model.dart';
import 'package:bus_ticket_booking_admin/features/counter_admins/views/counter_admin_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('password eye toggles and save button is absent', (tester) async {
    final admin = CounterAdminModel(
      id: 'counter_1',
      counterName: 'Dhaka Counter',
      email: 'counter@test.com',
      password: '••••••••',
      phoneNumber: '01700000000',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CounterAdminCard(
            admin: admin,
            onToggleActive: () {},
            onDelete: () {},
          ),
        ),
      ),
    );

    expect(find.text('Save Credentials'), findsNothing);
    expect(find.text('01700000000'), findsOneWidget);

    final passwordField = find.byKey(
      const ValueKey('counter_admin_password_field'),
    );
    final before = tester.widget<TextField>(passwordField).obscureText;
    await tester.tap(find.byIcon(Icons.visibility));
    await tester.pump();

    final after = tester.widget<TextField>(passwordField).obscureText;
    expect(before, isTrue);
    expect(after, isFalse);
  });

  testWidgets('delete action calls provided callback', (tester) async {
    var deleted = false;
    final admin = CounterAdminModel(
      id: 'counter_2',
      counterName: 'Sylhet Counter',
      email: 'sylhet@test.com',
      password: '••••••••',
      phoneNumber: '01800000000',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CounterAdminCard(
            admin: admin,
            onToggleActive: () {},
            onDelete: () => deleted = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Delete counter admin'));
    await tester.pump();
    expect(deleted, isTrue);
  });
}
