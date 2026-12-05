// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/admin_controller.dart';
import '../models/admin_section.dart';
import '../../analytics/views/analytics_view.dart';
import '../../fleet/views/fleet_view.dart';
import '../../routes/views/routes_view.dart';
import '../../bookings/views/bookings_view.dart';
import '../../pos/views/pos_view.dart';
import '../../payments/views/payments_view.dart';
import '../../coupons/views/coupons_view.dart';
import '../../reviews/views/reviews_view.dart';
import '../../add_bus/views/add_bus_view.dart';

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
                  _topbar(context, c, wide),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(wide ? 26 : 16),
                      child: _page(c),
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
        Row(
          children: [
            Image.asset(
              AppAssets.logo,
              width: 42,
              height: 42,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.directions_bus,
                color: AppColors.blueLight,
                size: 34,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Rai Bus\nAdmin',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Expanded(
          child: ListView(
            children: [
              for (final item in adminSections) _navItem(c, item, persistent),
            ],
          ),
        ),
        const Divider(),
        ListTile(
          leading: const CircleAvatar(radius: 17, child: Text('RI')),
          title: const Text('Raihan Islam', style: TextStyle(fontSize: 13)),
          subtitle: const Text(
            'Dhaka Dispatch Lead',
            style: TextStyle(fontSize: 11),
          ),
          contentPadding: EdgeInsets.zero,
        ),
      ],
    ),
  );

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

  Widget _topbar(BuildContext context, AdminController c, bool wide) =>
      Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            if (!wide)
              Builder(
                builder: (ctx) => IconButton(
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                  icon: const Icon(Icons.menu),
                ),
              ),
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: TextField(
                  onChanged: c.setSearch,
                  decoration: const InputDecoration(
                    hintText: 'Search bookings, routes...',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                ),
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () =>
                  Get.snackbar('Notifications', 'You are all caught up.'),
              icon: const Icon(Icons.notifications_none),
            ),
            const SizedBox(width: 8),
            const CircleAvatar(radius: 17, child: Text('RI')),
          ],
        ),
      );

  Widget _page(AdminController c) => switch (c.page) {
    'analytics' => const AnalyticsView(),
    'fleet' => const FleetView(),
    'addbus' => const AddBusView(),
    'routes' => const RoutesView(),
    'bookings' => const BookingsView(),
    'pos' => const PosView(),
    'payments' => const PaymentsView(),
    'coupons' => const CouponsView(),
    'reviews' => const ReviewsView(),
    _ => const AnalyticsView(),
  };
}
