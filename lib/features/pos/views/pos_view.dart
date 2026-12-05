// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';
import 'pos_checkout_card.dart';
import 'pos_seat_selector.dart';
import 'pos_ticket_actions.dart';

class PosView extends StatefulWidget {
  const PosView({super.key});
  @override
  State<PosView> createState() => _PosViewState();
}

class _PosViewState extends State<PosView> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  PosReceipt? _receipt;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AdminController>(
      builder: (c) {
        final bus = c.buses.firstWhere(
          (b) => b.name == c.selectedBus,
          orElse: () => c.buses.first,
        );
        final selector = PosSeatSelector(controller: c, bus: bus);
        final checkout = PosCheckoutCard(
          controller: c,
          bus: bus,
          nameCtrl: _name,
          phoneCtrl: _phone,
          receipt: _receipt,
          onIssue: () {
            final res = issueCounterTicket(c, _name, _phone, bus.fare);
            if (res != null) setState(() => _receipt = res);
          },
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PosHeader(),
            const SizedBox(height: 22),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 900) {
                  return Column(
                    children: [selector, const SizedBox(height: 16), checkout],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: selector),
                    const SizedBox(width: 16),
                    Expanded(child: checkout),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _PosHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        const titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Counter Ticket Booking',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
                letterSpacing: -0.2,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Issue walk-in counter tickets instantly \u2014 seats sync live with the Rai Bus passenger app.',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ],
        );

        final badge = Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.amber.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Text(
            'Walk-In Counter Mode',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.amber,
            ),
          ),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [titleBlock, const SizedBox(height: 12), badge],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Expanded(child: titleBlock),
            const SizedBox(width: 16),
            badge,
          ],
        );
      },
    );
  }
}
