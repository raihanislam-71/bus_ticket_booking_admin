// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/payment_models.dart';

class MfsWalletCard extends StatefulWidget {
  const MfsWalletCard({
    super.key,
    required this.wallet,
    required this.onToggle,
    required this.onSave,
  });

  final MfsWalletModel wallet;
  final VoidCallback onToggle;
  final void Function(String number, String type) onSave;

  @override
  State<MfsWalletCard> createState() => _MfsWalletCardState();
}

class _MfsWalletCardState extends State<MfsWalletCard> {
  late final TextEditingController _numCtrl = TextEditingController(
    text: widget.wallet.number,
  );
  late String _type = widget.wallet.accountType;

  @override
  void dispose() {
    _numCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.wallet;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.smartphone, color: AppColors.amber, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      w.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      w.shareSummary,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: w.enabled ? AppColors.amber : AppColors.muted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: widget.onToggle,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: w.enabled
                        ? AppColors.green.withValues(alpha: 0.15)
                        : AppColors.raised,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    w.enabled ? 'Enabled' : 'Paused',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: w.enabled ? AppColors.green : AppColors.muted,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final numField = _labeledField(
                'Receiving Number',
                TextField(
                  controller: _numCtrl,
                  style: const TextStyle(fontSize: 13, color: AppColors.text),
                  decoration: _inputDeco(),
                ),
              );
              final typeField = _labeledField(
                'Account Type',
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  isExpanded: true,
                  items: ['Merchant', 'Personal', 'Agent']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _type = v ?? _type),
                  decoration: _inputDeco(),
                ),
              );
              final saveBtn = FilledButton(
                onPressed: () => widget.onSave(_numCtrl.text, _type),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: AppColors.text,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Save'),
              );

              if (constraints.maxWidth < 460) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    numField,
                    const SizedBox(height: 10),
                    typeField,
                    const SizedBox(height: 10),
                    saveBtn,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(flex: 5, child: numField),
                  const SizedBox(width: 8),
                  Expanded(flex: 4, child: typeField),
                  const SizedBox(width: 8),
                  Expanded(flex: 3, child: saveBtn),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _labeledField(String label, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppColors.muted,
        ),
      ),
      const SizedBox(height: 5),
      child,
    ],
  );

  InputDecoration _inputDeco() => InputDecoration(
    filled: true,
    fillColor: AppColors.surface,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.outlineVariant)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.outlineVariant)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.blue)),
  );
}
