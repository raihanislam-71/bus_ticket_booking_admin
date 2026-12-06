// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/payments_controller.dart';

class GatewayAddForm extends StatefulWidget {
  const GatewayAddForm({super.key, required this.controller});
  final PaymentsController controller;

  @override
  State<GatewayAddForm> createState() => _GatewayAddFormState();
}

class _GatewayAddFormState extends State<GatewayAddForm> {
  final _name = TextEditingController();
  final _mid = TextEditingController();
  final _fee = TextEditingController(text: '1.5');
  String _provider = 'SSLCommerz';

  @override
  void dispose() {
    _name.dispose();
    _mid.dispose();
    _fee.dispose();
    super.dispose();
  }

  void _submit() {
    if (_name.text.trim().isEmpty || _mid.text.trim().isEmpty) return;
    widget.controller.addGateway(
      name: _name.text,
      provider: _provider,
      mid: _mid.text,
      fee: _fee.text,
    );
    _name.clear();
    _mid.clear();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final name = _field(
        'New Bank / Card Name',
        _name,
        hint: 'EBL Skybanking Visa',
      );
      final provider = _providerField();
      final mid = _field('Terminal / MID', _mid, hint: 'EBL-9021');
      final fee = _field('Fee %', _fee, number: true);
      final button = FilledButton.icon(
        onPressed: _submit,
        icon: const Icon(Icons.add_card, size: 18),
        label: const Text('Add Card'),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.blue,
          foregroundColor: AppColors.text,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      if (constraints.maxWidth < 780) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            name,
            const SizedBox(height: 10),
            provider,
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(flex: 2, child: mid),
                const SizedBox(width: 10),
                Expanded(child: fee),
              ],
            ),
            const SizedBox(height: 12),
            button,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(flex: 4, child: name),
          const SizedBox(width: 12),
          Expanded(flex: 3, child: provider),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: mid),
          const SizedBox(width: 12),
          Expanded(child: fee),
          const SizedBox(width: 12),
          button,
        ],
      );
    },
  );

  Widget _field(
    String label,
    TextEditingController controller, {
    String? hint,
    bool number = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(label),
      const SizedBox(height: 5),
      TextField(
        controller: controller,
        keyboardType: number ? TextInputType.number : null,
        style: const TextStyle(fontSize: 13, color: AppColors.text),
        decoration: _decoration(hint: hint),
      ),
    ],
  );

  Widget _providerField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label('Gateway Provider'),
      const SizedBox(height: 5),
      DropdownButtonFormField<String>(
        initialValue: _provider,
        isExpanded: true,
        items: ['SSLCommerz', 'Direct Bank', 'PortWallet', 'ShurjoPay']
            .map(
              (provider) =>
                  DropdownMenuItem(value: provider, child: Text(provider)),
            )
            .toList(),
        onChanged: (value) => setState(() => _provider = value ?? _provider),
        decoration: _decoration(),
      ),
    ],
  );

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: AppColors.muted,
    ),
  );

  InputDecoration _decoration({String? hint}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.outline),
    filled: true,
    fillColor: AppColors.surface,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.outlineVariant),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.outlineVariant),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.blue),
    ),
  );
}
