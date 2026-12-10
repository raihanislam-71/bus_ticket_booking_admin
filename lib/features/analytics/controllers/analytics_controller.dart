import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../core/services/admin_config_firestore_service.dart';
import '../../../core/utils/bus_schedule_helper.dart';
import '../../admin/models/bus_model.dart';
import '../models/analytics_data.dart';
import '../models/analytics_helpers.dart';

class AnalyticsController extends GetxController {
  String selectedRange = '7d';
  int? hoveredIndex;

  List<BusModel> _buses = const [];
  List<Map<String, dynamic>> _bookings = const [];
  Map<String, int> _upcomingByBusId = const {};
  double? _averageRating;
  bool _ratingLoading = false;
  Timer? _departureTimer;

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

  @override
  void onClose() {
    _departureTimer?.cancel();
    super.onClose();
  }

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
    if (range != '1d' && range != '7d' && range != '30d') return;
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
    final days = selectedRange == '30d'
        ? 30
        : selectedRange == '7d'
        ? 7
        : 1;
    final now = DateTime.now();
    final today = BusScheduleHelper.dateOnly(now);
    final todayStr = BusScheduleHelper.formatStorageDate(today);
    final cutoff = today.subtract(Duration(days: days - 1));
    final prevCutoff = cutoff.subtract(Duration(days: days));

    final activeBookings = _bookings.where(
      (b) => (b['status'] as String?)?.toLowerCase() != 'cancelled',
    );
    final filtered = <Map<String, dynamic>>[];
    int prevRev = 0;
    int prevSeats = 0;

    for (final b in activeBookings) {
      final rawTravel = (b['travelDate'] as String?) ?? '';
      final travelDt = BusScheduleHelper.parseStorageDate(rawTravel);
      final ts = b['createdAt'];
      final createdDt = ts is Timestamp
          ? ts.toDate()
          : (ts is DateTime
                ? ts
                : (ts is String ? DateTime.tryParse(ts) : null));
      final refDate =
          travelDt ?? (createdDt != null ? BusScheduleHelper.dateOnly(createdDt) : null);

      if (refDate == null) {
        filtered.add(b);
        continue;
      }

      if (!refDate.isBefore(cutoff) && !refDate.isAfter(today)) {
        filtered.add(b);
      } else if (!refDate.isBefore(prevCutoff) && refDate.isBefore(cutoff)) {
        prevRev += (b['totalAmount'] as num?)?.toInt() ?? 0;
        prevSeats += _bookingSeatCount(b);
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
      final seats = _bookingSeatCount(b);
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

    final activeBuses = _countActiveCoachesInRange(today, days);
    final rangeBuses = days == 1
        ? _buses
              .where(
                (b) =>
                    b.isActive &&
                    BusScheduleHelper.busRunsOnDate(
                      targetDate: today,
                      intervalDays: b.scheduleIntervalDays,
                      startDateRaw: b.scheduleStartDate,
                    ),
              )
              .toList()
        : _buses;
    final totalCap = rangeBuses.fold<int>(0, (s, b) => s + b.seats);
    final totalBooked = rangeBuses.fold<int>(0, (s, b) {
      final fromBookings = bookedByBusId[b.id] ?? bookedByBusName[b.name] ?? 0;
      final count = (days == 1 && b.activeTripDate(now) == todayStr && b.booked > fromBookings)
          ? b.booked
          : fromBookings;
      return s + count.clamp(0, b.seats);
    });
    final occ = totalCap > 0 ? (totalBooked * 100 / totalCap) : 0.0;

    final labels = <String>[];
    late final List<int> dailyRev;
    late final List<int> dailyTix;
    if (selectedRange == '1d') {
      labels.addAll(const ['00-06h', '06-12h', '12-18h', '18-24h']);
      dailyRev = List<int>.filled(4, 0);
      dailyTix = List<int>.filled(4, 0);
      for (final b in filtered) {
        final ts = b['createdAt'];
        final dt = ts is Timestamp
            ? ts.toDate()
            : (ts is DateTime
                  ? ts
                  : (ts is String ? DateTime.tryParse(ts) : null));
        final bucket = ((dt?.hour ?? 12) ~/ 6).clamp(0, 3);
        dailyRev[bucket] += (b['totalAmount'] as num?)?.toInt() ?? 0;
        dailyTix[bucket] += _bookingSeatCount(b);
      }
    } else if (selectedRange == '30d') {
      dailyRev = List<int>.filled(6, 0);
      dailyTix = List<int>.filled(6, 0);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      for (int i = 0; i < 6; i++) {
        final start = today.subtract(Duration(days: 29 - i * 5));
        final end = today.subtract(Duration(days: (25 - i * 5).clamp(0, 29)));
        labels.add('${months[start.month - 1]} ${start.day}\n- ${end.day}');
      }
      for (final b in filtered) {
        final rawTravel = (b['travelDate'] as String?) ?? '';
        final travelDt = BusScheduleHelper.parseStorageDate(rawTravel);
        final ts = b['createdAt'];
        final createdDt = ts is Timestamp
            ? ts.toDate()
            : (ts is DateTime ? ts : (ts is String ? DateTime.tryParse(ts) : null));
        final refDate = travelDt ?? (createdDt != null ? BusScheduleHelper.dateOnly(createdDt) : null);
        if (refDate == null) continue;
        final diff = today.difference(refDate).inDays;
        if (diff >= 0 && diff < 30) {
          final idx = ((29 - diff) ~/ 5).clamp(0, 5);
          dailyRev[idx] += (b['totalAmount'] as num?)?.toInt() ?? 0;
          dailyTix[idx] += _bookingSeatCount(b);
        }
      }
    } else {
      dailyRev = List<int>.filled(7, 0);
      dailyTix = List<int>.filled(7, 0);
      const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      for (int i = 6; i >= 0; i--) {
        final d = today.subtract(Duration(days: i));
        labels.add('${weekdays[d.weekday - 1]}\n(${months[d.month - 1]} ${d.day})');
      }
      for (final b in filtered) {
        final rawTravel = (b['travelDate'] as String?) ?? '';
        final travelDt = BusScheduleHelper.parseStorageDate(rawTravel);
        final ts = b['createdAt'];
        final createdDt = ts is Timestamp
            ? ts.toDate()
            : (ts is DateTime ? ts : (ts is String ? DateTime.tryParse(ts) : null));
        final refDate = travelDt ?? (createdDt != null ? BusScheduleHelper.dateOnly(createdDt) : null);
        if (refDate == null) continue;
        final diff = today.difference(refDate).inDays;
        if (diff >= 0 && diff < 7) {
          final idx = 6 - diff;
          dailyRev[idx] += (b['totalAmount'] as num?)?.toInt() ?? 0;
          dailyTix[idx] += _bookingSeatCount(b);
        }
      }
    }

    final revBadge = computeGrowthBadge(totalRev, prevRev);
    final tixBadge = computeGrowthBadge(totalSeats, prevSeats);
    final occBadge = ('$totalBooked/$totalCap', true);

    final comparisonLabel = switch (selectedRange) {
      '30d' => 'vs previous 30 days',
      '7d' => 'vs previous 7 days',
      _ => 'vs previous day',
    };

    final activeIdx = switch (selectedRange) {
      '1d' => (now.hour ~/ 6).clamp(0, 3),
      '30d' => 5,
      _ => 6,
    };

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
      comparisonLabel: comparisonLabel,
      activeIndex: activeIdx,
    );

    final upcomingByBusId = <String, int>{};
    for (final b in activeBookings) {
      final busId = (b['busId'] as String?) ?? '';
      if (busId.isEmpty) continue;
      final bus = busById[busId];
      if (bus == null) continue;
      final bDate = (b['travelDate'] as String?) ?? '';
      if (bDate.isNotEmpty && bDate != bus.activeTripDate(now)) continue;
      final seats = b['seats'] is List ? (b['seats'] as List).length : 1;
      upcomingByBusId[busId] = (upcomingByBusId[busId] ?? 0) + seats;
    }

    _upcomingByBusId = upcomingByBusId;
    paymentChannels = buildPaymentChannels(methodTotals);
    corridors = buildCorridors(routeStats);
    utilization = buildCoachUtilization(
      _buses,
      bookedByBusId: upcomingByBusId,
      now: now,
    );
    _scheduleDepartureRefresh(now);
  }

  void _scheduleDepartureRefresh(DateTime now) {
    _departureTimer?.cancel();
    if (Get.testMode || _buses.isEmpty) return;

    final today = BusScheduleHelper.formatStorageDate(
      BusScheduleHelper.dateOnly(now),
    );
    DateTime? nextDepartureToday;
    for (final bus in _buses) {
      if (!bus.isActive) continue;
      final next = bus.nextDeparture(now);
      if (next != null && next.travelDate == today) {
        if (nextDepartureToday == null ||
            next.departureAt.isBefore(nextDepartureToday)) {
          nextDepartureToday = next.departureAt;
        }
      }
    }

    _departureTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final tickNow = DateTime.now();
      if (nextDepartureToday != null && !tickNow.isBefore(nextDepartureToday)) {
        _buildMetrics();
        update();
        return;
      }
      utilization = buildCoachUtilization(
        _buses,
        bookedByBusId: _upcomingByBusId,
        now: tickNow,
      );
      update(['coach_utilization']);
    });
  }

  int _bookingSeatCount(Map<String, dynamic> b) {
    final raw = b['seats'];
    if (raw is List && raw.isNotEmpty) return raw.length;
    return 1;
  }

  int _countActiveCoachesInRange(DateTime today, int days) {
    return _buses.where((b) {
      if (!b.isActive) return false;
      final checkDays = days.clamp(1, 30);
      for (var d = 0; d < checkDays; d++) {
        if (BusScheduleHelper.busRunsOnDate(
          targetDate: today.add(Duration(days: d)),
          intervalDays: b.scheduleIntervalDays,
          startDateRaw: b.scheduleStartDate,
        )) {
          return true;
        }
      }
      return false;
    }).length;
  }
}
