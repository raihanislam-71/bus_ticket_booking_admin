import '../../../core/constants/app_colors.dart';
import '../../admin/models/bus_model.dart';
import 'analytics_data.dart';

String normalizePaymentMethod(String? raw) {
  final trimmed = (raw ?? '').trim();
  if (trimmed.isEmpty) return 'Cash';
  switch (trimmed.toLowerCase()) {
    case 'bkash':
      return 'bKash';
    case 'nagad':
      return 'Nagad';
    case 'rocket':
      return 'Rocket';
    case 'upay':
      return 'Upay';
    case 'card':
      return 'Card';
    case 'cash':
      return 'Cash';
    case 'cash (counter)':
      return 'Counter';
    case 'default':
      return '';
    default:
      return trimmed[0].toUpperCase() + trimmed.substring(1);
  }
}

(String, bool) computeGrowthBadge(num current, num previous) {
  if (previous > 0) {
    final pct = (current - previous) * 100 / previous;
    final sign = pct >= 0 ? '+' : '';
    return ('$sign${pct.toStringAsFixed(1)}%', pct >= 0);
  }
  if (current > 0) return ('+100.0%', true);
  return ('0.0%', true);
}

List<PaymentChannelItem> buildPaymentChannels(Map<String, int> methodTotals) {
  const palette = [
    AppColors.blue,
    AppColors.amber,
    AppColors.green,
    AppColors.outline,
    AppColors.blueLight,
    AppColors.burntOrange,
  ];
  final total = methodTotals.values.fold<int>(0, (a, b) => a + b);
  final sorted = methodTotals.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  var colorIdx = 0;
  return sorted.map((e) {
    final pct = total > 0 ? (e.value * 100 / total).round() : 0;
    return PaymentChannelItem(
      e.key,
      pct,
      palette[colorIdx++ % palette.length],
    );
  }).toList();
}

List<CorridorVolumeItem> buildCorridors(
  Map<String, Map<String, int>> routeStats,
) {
  final sorted = routeStats.entries.toList()
    ..sort((a, b) {
      final aTotal =
          (a.value['ac'] ?? 0) +
          (a.value['sleeper'] ?? 0) +
          (a.value['nonAc'] ?? 0);
      final bTotal =
          (b.value['ac'] ?? 0) +
          (b.value['sleeper'] ?? 0) +
          (b.value['nonAc'] ?? 0);
      return bTotal.compareTo(aTotal);
    });
  return sorted.take(10).map((e) {
    return CorridorVolumeItem(
      code: e.key.trim(),
      ac: e.value['ac'] ?? 0,
      sleeper: e.value['sleeper'] ?? 0,
      nonAc: e.value['nonAc'] ?? 0,
      counter: 0,
    );
  }).toList();
}

String formatRemainingTime(Duration diff) {
  if (diff.isNegative || diff.inSeconds <= 0) return '0h 00m 00s';
  final hours = diff.inHours;
  final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
  final seconds = (diff.inSeconds % 60).toString().padLeft(2, '0');
  return '${hours}h ${minutes}m ${seconds}s';
}

List<CoachUtilizationItem> buildCoachUtilization(
  List<BusModel> buses, {
  Map<String, int> bookedByBusId = const {},
  DateTime? now,
}) {
  final currentNow = now ?? DateTime.now();
  final upcoming =
      buses.where((b) => b.isActive).toList()
        ..sort((a, b) => BusModel.compareByNextDeparture(a, b, currentNow));

  return upcoming.take(5).map((b) {
    final fromBookings = b.id.isNotEmpty ? (bookedByBusId[b.id] ?? 0) : 0;
    final booked = b.booked > fromBookings ? b.booked : fromBookings;
    final pct = b.seats > 0 ? (booked * 100 / b.seats).round().clamp(0, 100) : 0;
    final depAt = b.nextDeparture(currentNow)?.departureAt;
    final remaining = depAt != null
        ? formatRemainingTime(depAt.difference(currentNow))
        : '';
    return CoachUtilizationItem(
      b.name,
      pct,
      pct >= 70 ? AppColors.green : AppColors.blue,
      route: b.route,
      duration: b.duration,
      departure: b.departure,
      remainingTime: remaining,
    );
  }).toList();
}

String resolveCorridorTier(
  Map<String, dynamic> booking,
  BusModel? bus,
) {
  final cls = ((booking['coachClass'] as String?) ??
          (booking['category'] as String?) ??
          bus?.coachClass ??
          'AC')
      .toLowerCase();
  if (cls.contains('sleeper')) return 'sleeper';
  if (cls.contains('non')) return 'nonAc';
  return 'ac';
}
