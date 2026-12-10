import 'package:bus_ticket_booking_admin/features/admin/controllers/admin_controller.dart';
import 'package:bus_ticket_booking_admin/features/notices/controllers/notices_controller.dart';
import 'package:bus_ticket_booking_admin/features/notices/views/notices_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.put(AdminController()..isLoggedIn = true);
    Get.put(NoticesController());
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Create Notice button opens dialog and publishes notice', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const GetMaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: NoticesView())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notices & Push Alerts'), findsOneWidget);
    expect(find.text('Create Notice'), findsOneWidget);
    expect(find.text('No notices published yet.'), findsOneWidget);

    await tester.tap(find.text('Create Notice'));
    await tester.pumpAndSettle();

    expect(find.text('Create & Send Notice'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Message'), findsNothing);
    expect(find.text('General'), findsNothing);
    expect(
      find.text(
        'Publishes to Firebase in-app notices & sends FCM push notification to all Mobile & Web users.',
      ),
      findsNothing,
    );
    expect(
      tester
          .widget<TextField>(find.byType(TextField).at(0))
          .decoration
          ?.hintText,
      'Enter a clear notice title',
    );
    expect(
      tester
          .widget<TextField>(find.byType(TextField).at(1))
          .decoration
          ?.hintText,
      'Describe the notice for passengers',
    );

    await tester.tap(find.text('Publish Notice'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a notice title.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Eid Schedule');
    await tester.enterText(
      find.byType(TextField).at(1),
      'Extra coaches added for Dhaka to Sylhet.',
    );
    await tester.tap(find.text('Publish Notice'));
    await tester.pumpAndSettle();

    expect(Get.find<NoticesController>().notices.length, 1);
    expect(find.text('Eid Schedule'), findsOneWidget);
    expect(
      find.text('Extra coaches added for Dhaka to Sylhet.'),
      findsOneWidget,
    );
    expect(Get.find<NoticesController>().notices.first.type, 'General');
    expect(find.text('General'), findsNothing);
    expect(find.text('Active'), findsNothing);
    expect(find.text('Push queued'), findsOneWidget);
    expect(find.textContaining('All Mobile & Web Users'), findsNothing);
    expect(find.byTooltip('Pause notice'), findsNothing);

    final metadataFinder = find.textContaining('By ');
    final metadata = tester.widget<Text>(metadataFinder);
    expect(metadata.style?.fontSize, 12);
    expect(
      tester.getTopLeft(metadataFinder).dy,
      lessThan(tester.getTopLeft(find.text('Eid Schedule')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Eid Schedule')).dy -
          tester.getTopLeft(metadataFinder).dy,
      lessThan(40),
    );

    await tester.longPress(find.text('Eid Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Delete notice?'), findsOneWidget);
    expect(
      find.text('Are you sure you want to delete "Eid Schedule"?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(Get.find<NoticesController>().notices, hasLength(1));

    await tester.longPress(find.text('Eid Schedule'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(Get.find<NoticesController>().notices, isEmpty);
  });
}
