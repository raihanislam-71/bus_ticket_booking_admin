import 'package:bus_ticket_booking_admin/core/bindings/initial_binding.dart';
import 'package:bus_ticket_booking_admin/features/admin/controllers/admin_controller.dart';
import 'package:bus_ticket_booking_admin/features/analytics/controllers/analytics_controller.dart';
import 'package:bus_ticket_booking_admin/features/counter_admins/controllers/counter_admins_controller.dart';
import 'package:bus_ticket_booking_admin/features/coupons/controllers/coupons_controller.dart';
import 'package:bus_ticket_booking_admin/features/payments/controllers/payments_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  test('InitialBinding lazily registers controllers and recreates after delete', () {
    InitialBinding().dependencies();

    expect(Get.isRegistered<AdminController>(), isTrue);
    expect(Get.isRegistered<CounterAdminsController>(), isTrue);
    expect(Get.isRegistered<AnalyticsController>(), isTrue);
    expect(Get.isRegistered<PaymentsController>(), isTrue);
    expect(Get.isRegistered<CouponsController>(), isTrue);

    final firstAnalytics = Get.find<AnalyticsController>();
    Get.delete<AnalyticsController>();

    // With fenix: true, Get.find recreates the controller instead of throwing.
    final recreatedAnalytics = Get.find<AnalyticsController>();
    expect(recreatedAnalytics, isNotNull);
    expect(identical(firstAnalytics, recreatedAnalytics), isFalse);
  });
}
