// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/payments_controller.dart';
import 'gateway_tile.dart';

class CardGatewaySection extends StatefulWidget {
  const CardGatewaySection({super.key, required this.controller});
  final PaymentsController controller;

  @override
  State<CardGatewaySection> createState() => _CardGatewaySectionState();
}

class _CardGatewaySectionState extends State<CardGatewaySection> {
  final _bankName = TextEditingController();
  final _mid = TextEditingController();
  final _fee = TextEditingController(text: '1.5');
  String _provider = 'SSLCommerz';

  @override
  void dispose() {
    _bankName.dispose();
    _mid.dispose();
    _fee.dispose();
    super.dispose();
  }

  void _submit() {
    if (_bankName.text.trim().isEmpty || _mid.text.trim().isEmpty) return;
    widget.controller.addGateway(
      name: _bankName.text,
      provider: _provider,
      mid: _mid.text,
      fee: _fee.text,
    );
    _bankName.clear();
    _mid.clear();
  }

  @override
  Widget build(BuildContext context) {
    final gateways = widget.controller.gateways;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Card & Bank Payment Options', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.text)),
                  SizedBox(height: 2),
                  Text('Configure supported debit/credit card networks and bank gateways shown at passenger checkout.', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
              Text('\u09F367,550 \u00B7 14% Card Share', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.amber, fontFeatures: [FontFeature.tabularFigures()])),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 680) {
                return Column(
                  children: [
                    for (int i = 0; i < gateways.length; i++) ...[
                      GatewayTile(gateway: gateways[i], onToggle: () => widget.controller.toggleGateway(gateways[i])),
                      if (i < gateways.length - 1) const SizedBox(height: 12),
                    ],
                  ],
                );
              }
              return Column(
                children: [
                  for (int i = 0; i < gateways.length; i += 2) ...[
                    Row(
                      children: [
                        Expanded(child: GatewayTile(gateway: gateways[i], onToggle: () => widget.controller.toggleGateway(gateways[i]))),
                        const SizedBox(width: 14),
                        Expanded(
                          child: i + 1 < gateways.length
                              ? GatewayTile(gateway: gateways[i + 1], onToggle: () => widget.controller.toggleGateway(gateways[i + 1]))
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                    if (i + 2 < gateways.length) const SizedBox(height: 14),
                  ],
                ],
              );
            },
          ),
          const Divider(height: 32, color: AppColors.outlineVariant),
          _buildAddForm(),
        ],
      ),
    );
  }

  Widget _buildAddForm() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final nameField = _field('New Bank / Card Name', _bankName, hint: 'EBL Skybanking Visa');
        final providerField = _providerDropdown();
        final midField = _field('Terminal / MID', _mid, hint: 'EBL-9021');
        final feeField = _field('Fee %', _fee, number: true);
        final addBtn = FilledButton.icon(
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
              nameField,
              const SizedBox(height: 10),
              providerField,
              const SizedBox(height: 10),
              Row(children: [Expanded(flex: 2, child: midField), const SizedBox(width: 10), Expanded(child: feeField)]),
              const SizedBox(height: 12),
              addBtn,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(flex: 4, child: nameField),
            const SizedBox(width: 12),
            Expanded(flex: 3, child: providerField),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: midField),
            const SizedBox(width: 12),
            Expanded(child: feeField),
            const SizedBox(width: 12),
            addBtn,
          ],
        );
      },
    );
  }

  Widget _field(String label, TextEditingController ctrl, {String? hint, bool number = false}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted)),
      const SizedBox(height: 5),
      TextField(controller: ctrl, keyboardType: number ? TextInputType.number : null, style: const TextStyle(fontSize: 13, color: AppColors.text), decoration: _deco(hint: hint)),
    ],
  );

  Widget _providerDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Gateway Provider', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted)),
      const SizedBox(height: 5),
      DropdownButtonFormField<String>(
        initialValue: _provider,
        isExpanded: true,
        items: ['SSLCommerz', 'Direct Bank', 'PortWallet', 'ShurjoPay'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
        onChanged: (v) => setState(() => _provider = v ?? _provider),
        decoration: _deco(),
      ),
    ],
  );

  InputDecoration _deco({String? hint}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.outline),
    filled: true,
    fillColor: AppColors.surface,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.outlineVariant)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.outlineVariant)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.blue)),
  );
}
