// ignore_for_file: deprecated_member_use

import 'package:bus_ticket_booking_admin/core/constants/app_colors.dart';
import 'package:bus_ticket_booking_admin/features/coupons/models/coupon_model.dart';
import 'package:bus_ticket_booking_admin/features/admin/controllers/admin_controller.dart';
import 'package:bus_ticket_booking_admin/features/coupons/controllers/coupons_controller.dart';
import 'package:bus_ticket_booking_admin/features/coupons/views/coupon_builder_card.dart';
import 'package:bus_ticket_booking_admin/features/coupons/views/coupon_item_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  test('coupon usage shows used / totalLimit without remaining count', () {
    final coupon = CouponModel.fromFirestore({
      'code': 'NEW2026',
      'discountValue': 50,
      'usedCount': 23,
      'totalLimit': 100,
      'minSpend': 1000,
      'minSeats': 2,
    });

    expect(coupon.usageLabel, '23 / 100 used');
    expect(coupon.usageProgress, closeTo(0.23, 0.001));
    expect(coupon.minSpend, 1000);
    expect(coupon.minSeats, 2);

    final updated = coupon.withUsedCount(45);
    expect(updated.usageLabel, '45 / 100 used');
    expect(updated.usageProgress, closeTo(0.45, 0.001));
  });

  testWidgets('long press opens coupon actions without a visible delete icon', (
    tester,
  ) async {
    var edited = false;
    var deleted = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CouponItemCard(
            coupon: _coupon(),
            onToggle: () {},
            onEdit: () => edited = true,
            onDelete: () => deleted = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.text('Usage'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await tester.longPress(find.text('NEW2026'));
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);
    expect(find.byTooltip('Close'), findsOneWidget);
    final editButton = tester.widget<TextButton>(
      find.ancestor(of: find.text('Edit'), matching: find.byType(TextButton)),
    );
    expect(editButton.style?.backgroundColor?.resolve({}), AppColors.blue);
    expect(editButton.style?.foregroundColor?.resolve({}), Colors.white);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Coupon actions'), findsNothing);

    await tester.longPress(find.text('NEW2026'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(edited, isTrue);
    expect(deleted, isFalse);
  });

  testWidgets('choosing delete from coupon actions calls delete directly', (
    tester,
  ) async {
    var deleted = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CouponItemCard(
            coupon: _coupon(),
            onToggle: () {},
            onEdit: () {},
            onDelete: () => deleted = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('NEW2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(deleted, isTrue);
    expect(find.text('Delete coupon?'), findsNothing);
  });

  testWidgets('edit form is prefilled and keeps the coupon code fixed', (
    tester,
  ) async {
    Get.testMode = true;
    addTearDown(() {
      Get.reset();
      Get.testMode = false;
    });
    Get.put(AdminController());
    final controller = Get.put(CouponsController());

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CouponBuilderCard(
              controller: controller,
              editingCoupon: _coupon(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit Coupon'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
    final codeField = tester.widget<TextField>(
      find.byWidgetPredicate(
        (widget) => widget is TextField && widget.controller?.text == 'NEW2026',
      ),
    );
    expect(codeField.readOnly, isTrue);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is TextField && widget.controller?.text == '50',
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is TextField && widget.controller?.text == '3',
      ),
      findsOneWidget,
    );
  });
}

CouponModel _coupon() => CouponModel(
  code: 'NEW2026',
  campaign: 'New User',
  discountLabel: '\u09F350 Flat Discount',
  usageLabel: '3 / 100 used · 97 remaining',
  conditionsLabel: 'Min 3 Seats · Min Spend \u09F3500 · All Routes',
  startDateTime: DateTime(2026, 12, 10),
  endDateTime: DateTime(2026, 12, 20),
  discountValue: 50,
  minSpend: 500,
  minSeats: 3,
  totalLimit: 100,
  usedCount: 3,
);
