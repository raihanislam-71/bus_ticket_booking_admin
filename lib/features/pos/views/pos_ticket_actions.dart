// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/widgets/admin_widgets.dart';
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
    showAdminSnackbar(
      'Complete ticket details',
      'Add passenger name, phone, and at least one seat.',
      isError: true,
    );
    return null;
  }
  if (phone.text.trim().length != 11) {
    showAdminSnackbar(
      'Invalid phone number',
      'Phone number must be exactly 11 digits.',
      isError: true,
    );
    return null;
  }
  final total = fare * controller.selectedSeats.length;
  final passenger = name.text.trim();
  const method = 'Cash (Counter)';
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
