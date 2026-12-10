import 'package:bus_ticket_booking_admin/features/reviews/views/reviews_bus_list.dart';
import 'package:bus_ticket_booking_admin/features/reviews/views/reviews_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('fleet and review panels scroll independently', (tester) async {
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final buses = List.generate(
      20,
      (index) => <String, dynamic>{
        'name': 'Coach $index',
        'route': 'Dhaka to Sylhet',
        'rating': '0',
        'reviews': <Map<String, String>>[],
      },
    );
    final reviews = List.generate(
      20,
      (index) => <String, String>{
        'name': 'Passenger $index',
        'rating': '4.0',
        'message': 'Review $index',
        'date': '2026-12-11',
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              SizedBox(
                width: 350,
                child: ReviewsBusList(
                  buses: buses,
                  selectedIndex: 0,
                  onSelect: (_) {},
                ),
              ),
              SizedBox(
                width: 400,
                child: ReviewPanel(
                  bus: {
                    'name': 'Coach 0',
                    'route': 'Dhaka to Sylhet',
                    'rating': '4.0',
                    'reviews': reviews,
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byType(ReviewsBusList)).height,
      greaterThan(600),
    );
    expect(tester.getSize(find.byType(ReviewPanel)).height, greaterThan(600));
    expect(find.text('Coach 0'), findsWidgets);
    expect(find.text('Passenger 0'), findsOneWidget);

    await tester.drag(find.text('Passenger 0'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Coach 0'), findsWidgets);
    expect(find.text('Passenger 0'), findsNothing);

    await tester.drag(find.text('Coach 0').first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Passenger 0'), findsNothing);
    expect(find.text('Coach 5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
