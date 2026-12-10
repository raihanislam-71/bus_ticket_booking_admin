// ignore_for_file: deprecated_member_use

import 'package:bus_ticket_booking_admin/features/bookings/views/bookings_coach_group.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('booking table can restore after its trip is collapsed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      PageStorage(
        bucket: PageStorageBucket(),
        child: const MaterialApp(
          home: Scaffold(
            body: BookingsCoachGroup(
              busName: 'Dhaka → Chattogram',
              subtitle: 'Fri, 11 Dec 2026 · 7:00 AM · ৳300 / seat · AC',
              rows: [
                {
                  'id': 'RB1796',
                  'name': 'Passenger',
                  'phone': '0123456789',
                  'seat': '1',
                  'travelDate': '2026-12-11',
                  'fare': '৳300',
                  'method': 'Cash',
                  'status': 'Confirmed',
                },
              ],
              onToggleStatus: _ignoreBooking,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ExpansionTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ExpansionTile));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

void _ignoreBooking(Map<String, String> booking) {}
