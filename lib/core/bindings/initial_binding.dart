import 'package:get/get.dart';

import '../../features/admin/controllers/admin_controller.dart';
import '../../features/analytics/controllers/analytics_controller.dart';
import '../../features/counter_admins/controllers/counter_admins_controller.dart';
import '../../features/coupons/controllers/coupons_controller.dart';
import '../../features/notices/controllers/notices_controller.dart';
import '../../features/payments/controllers/payments_controller.dart';
import '../../features/support/controllers/support_controller.dart';

/// Global GetX binding that lazily registers all app controllers with
/// `fenix: true` so they load on demand and never fail on back-navigation.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    _lazyPut<CounterAdminsController>(() => CounterAdminsController());
    _lazyPut<AdminController>(() => AdminController());
    _lazyPut<AnalyticsController>(() => AnalyticsController());
    _lazyPut<PaymentsController>(() => PaymentsController());
    _lazyPut<CouponsController>(() => CouponsController());
    _lazyPut<NoticesController>(() => NoticesController());
    _lazyPut<SupportController>(() => SupportController());
  }

  void _lazyPut<T>(T Function() builder) {
    if (!Get.isRegistered<T>()) {
      Get.lazyPut<T>(builder, fenix: true);
    }
  }
}
