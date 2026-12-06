import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/models/bus_model.dart';
import '../models/analytics_data.dart';

class AnalyticsController extends GetxController {
  String selectedRange = '7d';
  int? hoveredIndex;

  List<BusModel> _buses = const [];
  List<Map<String, dynamic>> _bookings = const [];

  AnalyticsDataset _dataset = const AnalyticsDataset(
    revenue: '৳0',
    tickets: '0',
    occupancy: '0%',
    activeCoaches: '0 / 0',
    labels: ['D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7'],
    dailyRevenue: [0, 0, 0, 0, 0, 0, 0],
    dailyTickets: [0, 0, 0, 0, 0, 0, 0],
  );
  List<PaymentChannelItem> paymentChannels = const [];
  List<CorridorVolumeItem> corridors = const [];
  List<CoachUtilizationItem> utilization = const [];

  AnalyticsDataset get current => _dataset;

  void recompute({
    required List<BusModel> buses,
    required List<Map<String, dynamic>> bookings,
  }) {
    _buses = buses;
    _bookings = bookings;
    _buildMetrics();
    update();
  }

  void setRange(String range) {
    if (selectedRange == range) return;
    selectedRange = range;
    hoveredIndex = null;
    _buildMetrics();
    update();
  }

  void setHoveredIndex(int? index) {
    if (hoveredIndex == index) return;
    hoveredIndex = index;
    update();
  }

  void _buildMetrics() {
    final days = selectedRange == '90d'
        ? 90
        : selectedRange == '30d'
        ? 30
        : 7;
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final filtered = _bookings.where((b) {
      if ((b['status'] as String?)?.toLowerCase() == 'cancelled') return false;
      final ts = b['createdAt'];
      if (ts is Timestamp) return ts.toDate().isAfter(cutoff);
      return true;
    }).toList();

    int totalRev = 0;
    int totalSeats = 0;
    final methodTotals = <String, int>{};
    final routeStats = <String, Map<String, int>>{};

    for (final b in filtered) {
      final amount = (b['totalAmount'] as num?)?.toInt() ?? 0;
      final seats = b['seats'] is List ? (b['seats'] as List).length : 1;
      totalRev += amount;
      totalSeats += seats;

      final method = ((b['paymentMethod'] as String?) ?? 'Cash').trim();
      methodTotals[method] = (methodTotals[method] ?? 0) + 1;

      final route = (b['route'] as String?) ?? 'Other';
      final bucket = routeStats.putIfAbsent(
        route,
        () => {'ac': 0, 'sleeper': 0, 'nonAc': 0, 'counter': 0},
      );
      if ((b['source'] as String?) == 'counter_pos') {
        bucket['counter'] = (bucket['counter'] ?? 0) + seats;
      } else {
        bucket['ac'] = (bucket['ac'] ?? 0) + seats;
      }
    }

    final activeBuses = _buses.where((b) => b.isActive).length;
    final totalCap = _buses.fold<int>(0, (s, b) => s + b.seats);
    final totalBooked = _buses.fold<int>(0, (s, b) => s + b.booked);
    final occ = totalCap > 0 ? (totalBooked * 100 / totalCap) : 0.0;

    final now = DateTime.now();
    final labels = <String>[];
    final dailyRev = List<int>.filled(7, 0);
    final dailyTix = List<int>.filled(7, 0);
    for (int i = 6; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      labels.add('${d.month}/${d.day}');
    }
    for (final b in filtered) {
      final ts = b['createdAt'];
      if (ts is Timestamp) {
        final diff = now.difference(ts.toDate()).inDays;
        if (diff >= 0 && diff < 7) {
          final idx = 6 - diff;
          dailyRev[idx] += (b['totalAmount'] as num?)?.toInt() ?? 0;
          dailyTix[idx] += b['seats'] is List ? (b['seats'] as List).length : 1;
        }
      }
    }

    _dataset = AnalyticsDataset(
      revenue: '৳$totalRev',
      tickets: '$totalSeats',
      occupancy: '${occ.toStringAsFixed(1)}%',
      activeCoaches: '$activeBuses / ${_buses.length}',
      labels: labels,
      dailyRevenue: dailyRev,
      dailyTickets: dailyTix,
    );

    final palette = [
      AppColors.blue,
      AppColors.amber,
      AppColors.green,
      AppColors.outline,
      AppColors.blueLight,
      AppColors.burntOrange,
    ];
    final totalMethods = methodTotals.values.fold<int>(0, (a, b) => a + b);
    var colorIdx = 0;
    paymentChannels = methodTotals.entries.map((e) {
      final pct = totalMethods > 0 ? (e.value * 100 / totalMethods).round() : 0;
      return PaymentChannelItem(
        e.key,
        pct,
        palette[colorIdx++ % palette.length],
      );
    }).toList();

    corridors = routeStats.entries.take(5).map((e) {
      final short = e.key.replaceAll('→', '→').split(' ').take(3).join(' ');
      return CorridorVolumeItem(
        code: short,
        ac: e.value['ac'] ?? 0,
        sleeper: e.value['sleeper'] ?? 0,
        nonAc: e.value['nonAc'] ?? 0,
        counter: e.value['counter'] ?? 0,
      );
    }).toList();

    utilization = _buses.take(5).map((b) {
      final pct = b.seats > 0 ? (b.booked * 100 / b.seats).round() : 0;
      return CoachUtilizationItem(
        b.name,
        pct,
        pct >= 70 ? AppColors.green : AppColors.blue,
      );
    }).toList();
  }
}
