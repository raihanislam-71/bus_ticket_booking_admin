// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';
import '../../admin/models/bus_model.dart';
import 'pos_ticket_actions.dart';
import 'pos_widgets.dart';

class PosCheckoutCard extends StatelessWidget {
  const PosCheckoutCard({
    super.key,
    required this.controller,
    required this.bus,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.receipt,
    required this.onIssue,
  });

  final AdminController controller;
  final BusModel bus;
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final PosReceipt? receipt;
  final VoidCallback onIssue;

  @override
  Widget build(BuildContext context) {
    final sortedSeats = controller.selectedSeats.toList()..sort();
    final total = bus.fare * sortedSeats.length;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Passenger & Payment Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final nameField = _field('Passenger Name', nameCtrl, 'Karim Uddin');
                  final phoneField = _field('Phone Number', phoneCtrl, '01712345678', phone: true);
                  if (constraints.maxWidth < 460) {
                    return Column(
                      children: [nameField, const SizedBox(height: 12), phoneField],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: nameField),
                      const SizedBox(width: 12),
                      Expanded(child: phoneField),
                    ],
                  );
                },
              ),
              const SizedBox(height: 14),
              const Text(
                'Counter Payment Method',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: controller.paymentMethod,
                isExpanded: true,
                items: ['Cash (Counter)', 'bKash', 'Nagad', 'Card Payment']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    controller.paymentMethod = v;
                    controller.update();
                  }
                },
                decoration: _deco(),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Selected Seats',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          sortedSeats.isEmpty ? 'None' : sortedSeats.join(', '),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.text,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Total Fare',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted),
                        ),
                        Text(
                          '\u09F3$total',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppColors.amber,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onIssue,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    foregroundColor: AppColors.text,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Issue Counter Ticket', style: TextStyle(fontWeight: FontWeight.w500)),
                ),
              ),
            ],
          ),
        ),
        if (receipt != null) ...[
          const SizedBox(height: 14),
          PosReceiptCard(receipt: receipt!),
        ],
      ],
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint, {bool phone = false}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted)),
      const SizedBox(height: 6),
      TextField(
        controller: ctrl,
        keyboardType: phone ? TextInputType.phone : null,
        style: const TextStyle(fontSize: 14, color: AppColors.text),
        decoration: _deco(hint: hint),
      ),
    ],
  );

  InputDecoration _deco({String? hint}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.outline),
    filled: true,
    fillColor: AppColors.surface,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.outlineVariant)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.outlineVariant)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.blue)),
  );
}
