// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../admin/controllers/admin_controller.dart';

class PosReceipt {
  const PosReceipt({required this.id, required this.summary});
  final String id;
  final String summary;
}

PosReceipt? issueCounterTicket(
  AdminController controller,
  TextEditingController name,
  TextEditingController phone,
  int fare,
) {
  if (name.text.trim().isEmpty ||
      phone.text.trim().isEmpty ||
      controller.selectedSeats.isEmpty) {
    Get.snackbar(
      'Complete ticket details',
      'Add passenger name, phone, and at least one seat.',
    );
    return null;
  }
  final total = fare * controller.selectedSeats.length;
  final passenger = name.text.trim();
  final method = controller.paymentMethod;
  controller.addBooking(passenger, phone.text.trim(), method);
  final latest = controller.bookings.first;
  name.clear();
  phone.clear();
  return PosReceipt(
    id: latest['id'] ?? '',
    summary:
        '$passenger \u00B7 Seats: ${latest['seat']} \u00B7 Paid via $method \u00B7 \u09F3$total',
  );
}
