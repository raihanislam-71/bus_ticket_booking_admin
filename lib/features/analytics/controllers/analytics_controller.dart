import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../core/services/admin_config_firestore_service.dart';
import '../../admin/models/bus_model.dart';
import '../models/analytics_data.dart';
import '../models/analytics_helpers.dart';

class AnalyticsController extends GetxController {
  String selectedRange = '7d';
  int? hoveredIndex;

  List<BusModel> _buses = const [];
  List<Map<String, dynamic>> _bookings = const [];
  double? _averageRating;
  bool _ratingLoading = false;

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
    double? averageRating,
  }) {
    _buses = buses;
    _bookings = bookings;
    if (averageRating != null) _averageRating = averageRating;
    _buildMetrics();
    update();
    if (averageRating == null &&
        !Get.testMode &&
        !_ratingLoading &&
        buses.isNotEmpty) {
      _refreshAverageRating();
    }
  }

  Future<void> _refreshAverageRating() async {
    _ratingLoading = true;
    try {
      final service = AdminConfigFirestoreService();
      double sum = 0;
      int count = 0;
      for (final bus in _buses) {
        if (bus.id.isEmpty) continue;
        final reviews = await service.fetchBusReviews(bus.id);
        for (final r in reviews) {
          final rating = (r['rating'] as num?)?.toDouble();
          if (rating != null) {
            sum += rating;
            count++;
          }
        }
      }
      _averageRating = count > 0 ? sum / count : 0.0;
      _buildMetrics();
      update();
    } catch (_) {
      // Keep existing rating if review fetch fails.
    } finally {
      _ratingLoading = false;
    }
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
    final now = DateTime.now();
    final cutoff = now.subtract(Duration(days: days));
    final prevCutoff = now.subtract(Duration(days: days * 2));

    final activeBookings = _bookings.where(
      (b) => (b['status'] as String?)?.toLowerCase() != 'cancelled',
    );
    final filtered = <Map<String, dynamic>>[];
    int prevRev = 0;
    int prevSeats = 0;

    for (final b in activeBookings) {
      final ts = b['createdAt'];
      if (ts is Timestamp) {
        final dt = ts.toDate();
        if (dt.isAfter(cutoff)) {
          filtered.add(b);
        } else if (dt.isAfter(prevCutoff)) {
          prevRev += (b['totalAmount'] as num?)?.toInt() ?? 0;
          prevSeats += b['seats'] is List ? (b['seats'] as List).length : 1;
        }
      } else {
        filtered.add(b);
      }
    }

    int totalRev = 0;
    int totalSeats = 0;
    final methodTotals = <String, int>{};
    final routeStats = <String, Map<String, int>>{};
    final bookedByBusId = <String, int>{};
    final bookedByBusName = <String, int>{};
    final busById = {for (final bus in _buses) if (bus.id.isNotEmpty) bus.id: bus};
    final busByName = {for (final bus in _buses) bus.name: bus};

    for (final b in filtered) {
      final amount = (b['totalAmount'] as num?)?.toInt() ?? 0;
      final seats = b['seats'] is List ? (b['seats'] as List).length : 1;
      totalRev += amount;
      totalSeats += seats;

      final busId = (b['busId'] as String?) ?? '';
      final busName = (b['busName'] as String?) ?? '';
      if (busId.isNotEmpty) bookedByBusId[busId] = (bookedByBusId[busId] ?? 0) + seats;
      if (busName.isNotEmpty) bookedByBusName[busName] = (bookedByBusName[busName] ?? 0) + seats;

      final method = normalizePaymentMethod(b['paymentMethod'] as String?);
      methodTotals[method] = (methodTotals[method] ?? 0) + 1;

      final route = (b['route'] as String?) ?? 'Other';
      final bucket = routeStats.putIfAbsent(
        route,
        () => {'ac': 0, 'sleeper': 0, 'nonAc': 0, 'counter': 0},
      );
      final tier = resolveCorridorTier(b, busById[busId] ?? busByName[busName]);
      bucket[tier] = (bucket[tier] ?? 0) + seats;
    }

    final activeBuses = _buses.where((b) => b.isActive).length;
    final totalCap = _buses.fold<int>(0, (s, b) => s + b.seats);
    final totalBooked = _buses.fold<int>(0, (s, b) {
      final count = b.booked > 0
          ? b.booked
          : (bookedByBusId[b.id] ?? bookedByBusName[b.name] ?? 0);
      return s + count.clamp(0, b.seats);
    });
    final occ = totalCap > 0 ? (totalBooked * 100 / totalCap) : 0.0;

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

    final revBadge = computeGrowthBadge(totalRev, prevRev);
    final tixBadge = computeGrowthBadge(totalSeats, prevSeats);
    final occBadge = totalCap == 0
        ? ('0.0%', true)
        : prevSeats > 0
        ? computeGrowthBadge(totalSeats, prevSeats)
        : ('$totalBooked/$totalCap', true);

    _dataset = AnalyticsDataset(
      revenue: '৳$totalRev',
      tickets: '$totalSeats',
      occupancy: '${occ.toStringAsFixed(1)}%',
      activeCoaches: '$activeBuses / ${_buses.length}',
      labels: labels,
      dailyRevenue: dailyRev,
      dailyTickets: dailyTix,
      revenueBadge: revBadge.$1,
      revenueBadgePositive: revBadge.$2,
      ticketsBadge: tixBadge.$1,
      ticketsBadgePositive: tixBadge.$2,
      occupancyBadge: occBadge.$1,
      occupancyBadgePositive: occBadge.$2,
      ratingBadge: (_averageRating ?? 0.0).toStringAsFixed(1),
    );

    paymentChannels = buildPaymentChannels(methodTotals);
    corridors = buildCorridors(routeStats);
    utilization = buildCoachUtilization(
      _buses,
      fallbackByBusId: bookedByBusId,
      fallbackByBusName: bookedByBusName,
    );
  }
}
