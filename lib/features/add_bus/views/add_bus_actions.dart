// ignore_for_file: deprecated_member_use
import 'package:get/get.dart';

import '../../../core/widgets/admin_widgets.dart';
import '../../admin/controllers/admin_controller.dart';
import '../../admin/models/bus_model.dart';

int fitSeatCount(int seats, int columns, int lastRow) {
  final maxRows = ((52 - lastRow) / columns).floor();
  final fullRows = ((seats - lastRow) / columns).round().clamp(4, maxRows);
  return fullRows * columns + lastRow;
}

String joinNonEmpty(String first, String second, String separator) =>
    [first.trim(), second.trim()].where((v) => v.isNotEmpty).join(separator);

String formatDuration(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return '';
  if (RegExp(r'[hm]', caseSensitive: false).hasMatch(text)) return text;
  if (text.contains(':')) {
    final p = text.split(':');
    final h = int.tryParse(p[0].trim()) ?? 0;
    final m = p.length > 1 ? (int.tryParse(p[1].trim()) ?? 0) : 0;
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }
  final hoursInt = int.tryParse(text);
  if (hoursInt != null) return '${hoursInt}h 00m';
  final hoursDec = double.tryParse(text);
  if (hoursDec != null) {
    final h = hoursDec.floor();
    final m = ((hoursDec - h) * 60).round();
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }
  return text;
}

String formatDistance(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return '';
  if (text.toLowerCase().contains('km')) return text;
  return '$text km';
}

String formatTimeWithPeriod(String raw, String period) {
  final text = raw.trim();
  if (text.isEmpty) return '';
  if (RegExp(r'\b(am|pm)\b', caseSensitive: false).hasMatch(text)) {
    return text.toUpperCase();
  }
  final normalized = text.replaceAll('.', ':');
  final formatted = normalized.contains(':') ? normalized : '$normalized:00';
  return '$formatted $period';
}

void publishBus({
  required String name,
  required String from,
  required String to,
  required String fare,
  required String originalFare,
  String discount = '',
  required String depArr,
  required String durDist,
  required int seats,
  required int columns,
  required int lastRowSeats,
  required String coachClass,
  required List<String> features,
  required String boardingPoint,
  required String dropoffPoint,
  String imageUrl = '',
  int scheduleIntervalDays = 1,
  String scheduleStartDate = '',
  int advanceBookingDays = 15,
  String? editingBusId,
  bool isActive = true,
}) {
  final enteredFare = int.tryParse(fare.trim());
  if (name.trim().isEmpty ||
      from.trim().isEmpty ||
      to.trim().isEmpty ||
      coachClass.trim().isEmpty ||
      enteredFare == null ||
      enteredFare <= 0 ||
      seats <= 0 ||
      ![3, 4].contains(columns) ||
      lastRowSeats <= 0) {
    showAdminSnackbar(
      'Complete required fields',
      'Complete the bus details, fare and seat layout before publishing.',
      isError: true,
    );
    return;
  }
  final times = depArr.split('\u2192').map((e) => e.trim()).toList();
  final parts = durDist.split('\u00B7').map((e) => e.trim()).toList();
  final originalPrice = int.tryParse(originalFare.trim());
  final discountAmount = int.tryParse(discount.trim());
  final fareValue = enteredFare;
  final fareToPublish =
      originalPrice != null && discountAmount != null && discountAmount > 0
      ? (originalPrice - discountAmount).clamp(0, originalPrice)
      : fareValue;
  final controller = Get.find<AdminController>();
  final departure = times.isNotEmpty && times.first.isNotEmpty
      ? times.first
      : '08:00 AM';
  final arrival = times.length > 1 ? times[1] : '';
  final duration = parts.isNotEmpty ? parts.first : '';
  final distance = parts.length > 1 ? parts[1] : '';
  final origFare = discountAmount != null && discountAmount > 0
      ? originalPrice
      : null;
  final disc = discountAmount != null && discountAmount > 0
      ? discountAmount
      : null;

  if (editingBusId != null && editingBusId.isNotEmpty) {
    controller.updateBusDetails(
      BusModel(
        id: editingBusId,
        name: name.trim(),
        route: '${from.trim()} \u2192 ${to.trim()}',
        departure: departure,
        arrival: arrival,
        duration: duration,
        distance: distance,
        fare: fareToPublish,
        originalFare: origFare,
        discountAmount: disc,
        seats: seats,
        coachClass: coachClass,
        features: features,
        boardingPoint: boardingPoint.trim(),
        dropoffPoint: dropoffPoint.trim(),
        columns: columns,
        lastRowSeats: lastRowSeats,
        isActive: isActive,
        imageUrl: imageUrl,
        scheduleIntervalDays: scheduleIntervalDays,
        scheduleStartDate: scheduleStartDate,
        advanceBookingDays: advanceBookingDays,
      ),
    );
    showAdminSnackbar('Bus updated', '${name.trim()} details were saved.');
    return;
  }

  controller.addBus(
    name.trim(),
    '${from.trim()} \u2192 ${to.trim()}',
    fareToPublish,
    seats,
    coachClass: coachClass,
    features: features,
    boardingPoint: boardingPoint.trim(),
    dropoffPoint: dropoffPoint.trim(),
    departure: departure,
    arrival: arrival,
    duration: duration,
    distance: distance,
    originalFare: origFare,
    discountAmount: disc,
    columns: columns,
    lastRowSeats: lastRowSeats,
    imageUrl: imageUrl,
    scheduleIntervalDays: scheduleIntervalDays,
    scheduleStartDate: scheduleStartDate,
    advanceBookingDays: advanceBookingDays,
  );
  showAdminSnackbar('Bus published', '${name.trim()} was added to the fleet.');
}
