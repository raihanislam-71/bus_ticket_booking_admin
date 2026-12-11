// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/admin_controller.dart';
import '../models/admin_section.dart';
import 'admin_profile_tile.dart';
import '../../analytics/views/analytics_view.dart';
import '../../fleet/views/fleet_view.dart';
import '../../routes/views/routes_view.dart';
import '../../bookings/views/bookings_view.dart';
import '../../payments/views/payments_view.dart';
import '../../coupons/views/coupons_view.dart';
import '../../notices/views/notices_view.dart';
import '../../reviews/views/reviews_view.dart';
import '../../support/views/support_view.dart';
import '../../add_bus/views/add_bus_view.dart';
import '../../counter_admins/views/counter_admins_view.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});
  @override
  Widget build(BuildContext context) => GetBuilder<AdminController>(
    builder: (c) {
      final wide = MediaQuery.sizeOf(context).width >= 980;
      return Scaffold(
        drawer: wide ? null : Drawer(child: _nav(c, false)),
        body: Row(
          children: [
            if (wide) SizedBox(width: 238, child: _nav(c, true)),
            Expanded(
              child: Column(
                children: [
                  if (!wide)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Builder(
                          builder: (ctx) => IconButton(
                            onPressed: () => Scaffold.of(ctx).openDrawer(),
                            icon: const Icon(Icons.menu),
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: ScrollConfiguration(
                      behavior: const _AdminNoScrollbarBehavior(),
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(wide ? 26 : 16),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 150),
                          switchInCurve: Curves.easeOut,
                          switchOutCurve: Curves.easeIn,
                          layoutBuilder: (currentChild, previousChildren) =>
                              Stack(
                                alignment: Alignment.topLeft,
                                children: [...previousChildren, ?currentChild],
                              ),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(opacity: animation, child: child),
                          child: KeyedSubtree(
                            key: ValueKey(
                              '${c.page}_${c.editingBus?.id ?? ''}',
                            ),
                            child: _page(c),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _nav(AdminController c, bool persistent) => Container(
    color: AppColors.sidebar,
    padding: const EdgeInsets.fromLTRB(14, 20, 14, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.sidebar,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              Image.asset(
                AppAssets.logo,
                width: 38,
                height: 38,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.directions_bus,
                  color: AppColors.blueLight,
                  size: 34,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Rai Bus',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: (c.isMainAdmin ? AppColors.amber : AppColors.blue)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  c.isMainAdmin ? 'Main' : 'Sub',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: c.isMainAdmin
                        ? AppColors.amber
                        : AppColors.blueLight,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Expanded(
          child: ListView(
            children: [
              for (final item in adminSections)
                if (!item.mainAdminOnly || c.isMainAdmin)
                  _navItem(c, item, persistent),
            ],
          ),
        ),
        const Divider(),
        const SizedBox(height: 6),
        AdminProfileTile(controller: c, onLogout: () => _confirmLogout(c)),
      ],
    ),
  );

  Future<void> _confirmLogout(AdminController c) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
    if (confirmed == true) {
      c.logout();
      Get.snackbar('Logged out', 'Rai Bus Admin session ended.');
    }
  }

  Widget _navItem(AdminController c, AdminSection item, bool persistent) {
    final active = c.page == item.page;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: AppColors.sidebar,
        borderRadius: BorderRadius.circular(9),
        child: ListTile(
          selected: active,
          dense: true,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
          selectedTileColor: AppColors.blue.withValues(alpha: .2),
          leading: Icon(
            item.icon,
            size: 19,
            color: active ? AppColors.blueLight : AppColors.muted,
          ),
          title: Text(
            item.label,
            style: TextStyle(
              fontSize: 13,
              color: active ? AppColors.text : AppColors.muted,
            ),
          ),
          onTap: () {
            c.go(item.page);
            if (!persistent) Get.back();
          },
        ),
      ),
    );
  }

  Widget _page(AdminController c) => switch (c.page) {
    'analytics' => const AnalyticsView(),
    'fleet' => const FleetView(),
    'addbus' => const AddBusView(),
    'routes' => const RoutesView(),
    'bookings' => const BookingsView(),
    'payments' => const PaymentsView(),
    'coupons' => const CouponsView(),
    'notices' => const NoticesView(),
    'reviews' => const ReviewsView(),
    'support' => const SupportView(),
    'counter_admins' =>
      c.isMainAdmin ? const CounterAdminsView() : const AnalyticsView(),
    _ => const AnalyticsView(),
  };
}

class _AdminNoScrollbarBehavior extends ScrollBehavior {
  const _AdminNoScrollbarBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
