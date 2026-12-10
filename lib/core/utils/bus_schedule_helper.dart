/// Schedule, next-departure, and 24-hour counter-booking helper for Admin.
class BusScheduleHelper {
  BusScheduleHelper._();

  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static String formatStorageDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? parseStorageDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final parsed = DateTime.tryParse(raw.trim());
    return parsed == null ? null : dateOnly(parsed);
  }

  static String formatDisplayDate(DateTime date) {
    final dayName = _weekdays[date.weekday - 1];
    final monthName = _months[date.month - 1];
    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  static int? parseTimeMinutes(String raw) {
    final match = RegExp(
      r'^\s*(\d{1,2})[:.](\d{2})\s*(AM|PM)?\s*$',
      caseSensitive: false,
    ).firstMatch(raw);
    if (match == null) return null;

    var hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null || minute < 0 || minute > 59) {
      return null;
    }

    final period = match.group(3)?.toUpperCase();
    if (period != null) {
      if (hour < 1 || hour > 12) return null;
      if (period == 'AM') {
        if (hour == 12) hour = 0;
      } else if (period == 'PM') {
        if (hour != 12) hour += 12;
      }
    } else if (hour < 0 || hour > 23) {
      return null;
    }
    return hour * 60 + minute;
  }

  static bool busRunsOnDate({
    required DateTime targetDate,
    required int intervalDays,
    String? startDateRaw,
  }) {
    if (intervalDays <= 0) return false;
    final target = dateOnly(targetDate);
    final start = parseStorageDate(startDateRaw);
    if (start != null && target.isBefore(start)) return false;
    if (intervalDays == 1) return true;

    final base = start ?? DateTime(2026, 1, 1);
    final diff = target.difference(base).inDays;
    return diff.abs() % intervalDays == 0;
  }

  static ({String travelDate, DateTime departureAt})? nextDeparture({
    required int intervalDays,
    String? startDateRaw,
    required String departureTime,
    DateTime? now,
  }) {
    final currentNow = now ?? DateTime.now();
    final today = dateOnly(currentNow);
    final depMinutes = parseTimeMinutes(departureTime) ?? (23 * 60 + 59);

    for (var offset = 0; offset <= 30; offset++) {
      final candidate = today.add(Duration(days: offset));
      if (!busRunsOnDate(
        targetDate: candidate,
        intervalDays: intervalDays,
        startDateRaw: startDateRaw,
      )) {
        continue;
      }
      final depAt = DateTime(
        candidate.year,
        candidate.month,
        candidate.day,
        depMinutes ~/ 60,
        depMinutes % 60,
      );
      if (depAt.isAfter(currentNow)) {
        return (travelDate: formatStorageDate(candidate), departureAt: depAt);
      }
    }
    return null;
  }

  static bool canIssueCounterTicket({
    required int intervalDays,
    String? startDateRaw,
    required String departureTime,
    DateTime? now,
  }) {
    final currentNow = now ?? DateTime.now();
    final next = nextDeparture(
      intervalDays: intervalDays,
      startDateRaw: startDateRaw,
      departureTime: departureTime,
      now: currentNow,
    );
    if (next == null) return false;
    final minsUntil = next.departureAt.difference(currentNow).inMinutes;
    return minsUntil >= 0 && minsUntil <= 12 * 60;
  }

  static bool isPreBooking({
    required String? travelDateRaw,
    required String departureTime,
    DateTime? now,
  }) {
    final day = parseStorageDate(travelDateRaw);
    if (day == null) return false;
    final depMinutes = parseTimeMinutes(departureTime) ?? (23 * 60 + 59);
    final depAt = DateTime(
      day.year,
      day.month,
      day.day,
      depMinutes ~/ 60,
      depMinutes % 60,
    );
    return depAt.difference(now ?? DateTime.now()).inMinutes > 24 * 60;
  }
}
