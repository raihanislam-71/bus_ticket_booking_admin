// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

class AdminSection {
  const AdminSection(
    this.label,
    this.icon,
    this.page, {
    this.mainAdminOnly = false,
  });

  final String label;
  final IconData icon;
  final String page;
  final bool mainAdminOnly;
}

const adminSections = [
  AdminSection('Analytics', Icons.analytics, 'analytics'),
  AdminSection('Live Fleet', Icons.directions_bus_outlined, 'fleet'),
  AdminSection('Add Bus', Icons.add_circle_outline, 'addbus'),
  AdminSection('Routes & Fares', Icons.alt_route, 'routes'),
  AdminSection('Bookings', Icons.confirmation_number_outlined, 'bookings'),
  AdminSection('Payments', Icons.account_balance_wallet_outlined, 'payments'),
  AdminSection('Coupons', Icons.local_activity_outlined, 'coupons'),
  AdminSection('Notices', Icons.campaign_outlined, 'notices'),
  AdminSection('Reviews', Icons.star_outline, 'reviews'),
  AdminSection('Support', Icons.support_agent_outlined, 'support'),
  AdminSection(
    'Counter Admins',
    Icons.admin_panel_settings_outlined,
    'counter_admins',
    mainAdminOnly: true,
  ),
];
