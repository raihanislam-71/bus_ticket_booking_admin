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
      return 'Cash (Counter)';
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
  if (current > 0) return ('New', true);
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
  return routeStats.entries.take(5).map((e) {
    return CorridorVolumeItem(
      code: e.key.trim(),
      ac: e.value['ac'] ?? 0,
      sleeper: e.value['sleeper'] ?? 0,
      nonAc: e.value['nonAc'] ?? 0,
      counter: e.value['counter'] ?? 0,
    );
  }).toList();
}

List<CoachUtilizationItem> buildCoachUtilization(
  List<BusModel> buses, {
  Map<String, int> fallbackByBusId = const {},
  Map<String, int> fallbackByBusName = const {},
}) {
  return buses.take(5).map((b) {
    final booked = b.booked > 0
        ? b.booked
        : (fallbackByBusId[b.id] ?? fallbackByBusName[b.name] ?? 0);
    final pct = b.seats > 0 ? (booked * 100 / b.seats).round().clamp(0, 100) : 0;
    return CoachUtilizationItem(
      b.name,
      pct,
      pct >= 70 ? AppColors.green : AppColors.blue,
    );
  }).toList();
}

String resolveCorridorTier(
  Map<String, dynamic> booking,
  BusModel? bus,
) {
  if ((booking['source'] as String?) == 'counter_pos') return 'counter';
  final cls = ((booking['coachClass'] as String?) ??
          (booking['category'] as String?) ??
          bus?.coachClass ??
          'AC')
      .toLowerCase();
  if (cls.contains('sleeper')) return 'sleeper';
  if (cls.contains('non')) return 'nonAc';
  return 'ac';
}
