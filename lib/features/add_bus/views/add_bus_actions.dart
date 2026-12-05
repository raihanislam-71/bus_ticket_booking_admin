// ignore_for_file: deprecated_member_use
import 'package:get/get.dart';

import '../../admin/controllers/admin_controller.dart';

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
    Get.snackbar(
      'Complete required fields',
      'Complete the bus details, fare and seat layout before publishing.',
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
  Get.find<AdminController>().addBus(
    name.trim(),
    '${from.trim()} \u2192 ${to.trim()}',
    fareToPublish,
    seats,
    coachClass: coachClass,
    features: features,
    boardingPoint: boardingPoint.trim(),
    dropoffPoint: dropoffPoint.trim(),
    departure: times.isNotEmpty && times.first.isNotEmpty
        ? times.first
        : '08:00 AM',
    arrival: times.length > 1 ? times[1] : '',
    distance: parts.length > 1 ? parts[1] : '',
    originalFare: discountAmount != null && discountAmount > 0
        ? originalPrice
        : null,
    discountAmount: discountAmount != null && discountAmount > 0
        ? discountAmount
        : null,
    columns: columns,
    lastRowSeats: lastRowSeats,
  );
  Get.snackbar('Bus published', '${name.trim()} was added to the fleet.');
}
