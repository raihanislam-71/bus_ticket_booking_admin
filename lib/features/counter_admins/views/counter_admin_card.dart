// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/counter_admin_model.dart';

class CounterAdminCard extends StatefulWidget {
  const CounterAdminCard({
    super.key,
    required this.admin,
    required this.onToggleActive,
    required this.onSave,
  });

  final CounterAdminModel admin;
  final VoidCallback onToggleActive;
  final void Function(String name, String email, String pass) onSave;

  @override
  State<CounterAdminCard> createState() => _CounterAdminCardState();
}

class _CounterAdminCardState extends State<CounterAdminCard> {
  late final TextEditingController _name = TextEditingController(
    text: widget.admin.counterName,
  );
  late final TextEditingController _email = TextEditingController(
    text: widget.admin.email,
  );
  late final TextEditingController _pass = TextEditingController(
    text: widget.admin.password,
  );
  bool _obscure = true;
  bool _saved = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.admin;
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
          Container(
            padding: const EdgeInsets.only(bottom: 12),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.storefront, color: AppColors.amber, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    a.counterName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                ),
                InkWell(
                  onTap: widget.onToggleActive,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: a.isActive
                          ? AppColors.green.withValues(alpha: 0.15)
                          : AppColors.raised,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      a.isActive ? 'Active' : 'Paused',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: a.isActive ? AppColors.green : AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _field('Counter Name', _name),
          const SizedBox(height: 10),
          _field('Sub-Admin Email', _email, type: TextInputType.emailAddress),
          const SizedBox(height: 10),
          _passwordField(),
          const SizedBox(height: 14),
          Row(
            children: [
              if (_saved)
                const Expanded(
                  child: Text(
                    'Credentials saved',
                    style: TextStyle(fontSize: 12, color: AppColors.green),
                  ),
                )
              else
                const Spacer(),
              FilledButton(
                onPressed: () {
                  widget.onSave(_name.text, _email.text, _pass.text);
                  setState(() => _saved = true);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: AppColors.text,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Save Credentials'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {TextInputType? type}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted)),
      const SizedBox(height: 5),
      TextField(controller: ctrl, keyboardType: type, style: const TextStyle(fontSize: 13, color: AppColors.text), decoration: _deco()),
    ],
  );

  Widget _passwordField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Password', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted)),
      const SizedBox(height: 5),
      TextField(
        controller: _pass,
        obscureText: _obscure,
        style: const TextStyle(fontSize: 13, color: AppColors.text),
        decoration: _deco(
          suffix: IconButton(
            onPressed: () => setState(() => _obscure = !_obscure),
            icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off, size: 18, color: AppColors.muted),
          ),
        ),
      ),
    ],
  );

  InputDecoration _deco({Widget? suffix}) => InputDecoration(
    filled: true,
    fillColor: AppColors.surface,
    isDense: true,
    suffixIcon: suffix,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.outlineVariant)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.outlineVariant)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.blue)),
  );
}
