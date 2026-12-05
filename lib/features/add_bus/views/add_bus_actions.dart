// ignore_for_file: deprecated_member_use
import 'package:get/get.dart';

import '../../admin/controllers/admin_controller.dart';

void publishBus({
  required String name,
  required String from,
  required String to,
  required String fare,
  required String originalFare,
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
  if (name.trim().isEmpty || from.trim().isEmpty || to.trim().isEmpty) {
    Get.snackbar(
      'Complete required fields',
      'Bus name and route are required.',
    );
    return;
  }
  final times = depArr.split('\u2192').map((e) => e.trim()).toList();
  final parts = durDist.split('\u00B7').map((e) => e.trim()).toList();
  Get.find<AdminController>().addBus(
    name.trim(),
    '${from.trim()} \u2192 ${to.trim()}',
    int.tryParse(fare.trim()) ?? 0,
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
    originalFare: int.tryParse(originalFare.trim()),
    columns: columns,
    lastRowSeats: lastRowSeats,
  );
  Get.snackbar('Bus published', '${name.trim()} was added to the fleet.');
}
