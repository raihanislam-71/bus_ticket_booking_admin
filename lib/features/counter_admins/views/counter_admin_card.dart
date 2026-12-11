// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../models/counter_admin_model.dart';

class CounterAdminCard extends StatefulWidget {
  const CounterAdminCard({
    super.key,
    required this.admin,
    required this.onToggleActive,
    required this.onDelete,
  });

  final CounterAdminModel admin;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;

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
  late final TextEditingController _phone = TextEditingController(
    text: widget.admin.phoneNumber,
  );
  bool _obscure = true;

  @override
  void didUpdateWidget(covariant CounterAdminCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_name.text != widget.admin.counterName) _name.text = widget.admin.counterName;
    if (_email.text != widget.admin.email) _email.text = widget.admin.email;
    if (_phone.text != widget.admin.phoneNumber) _phone.text = widget.admin.phoneNumber;
    _syncPasswordText();
  }

  void _syncPasswordText() {
    final target = !_obscure && widget.admin.password == '••••••••'
        ? 'Password not saved'
        : widget.admin.password;
    if (_pass.text != target) _pass.text = target;
  }

  void _togglePasswordVisibility() => setState(() {
    _obscure = !_obscure;
    _syncPasswordText();
  });

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _phone.dispose();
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
              border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
            ),
            child: Row(
              children: [
                const Icon(Icons.storefront, color: AppColors.amber, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    a.counterName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.text),
                  ),
                ),
                Switch(
                  key: ValueKey('counter_admin_switch_${a.id}'),
                  value: a.isActive,
                  onChanged: (_) => widget.onToggleActive(),
                  activeThumbColor: AppColors.green,
                  activeTrackColor: AppColors.green.withValues(alpha: 0.35),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Delete counter admin',
                  onPressed: widget.onDelete,
                  icon: const Icon(Icons.delete_outline, size: 19, color: AppColors.red),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _field('Counter Name', _name),
          const SizedBox(height: 10),
          _field('Sub-Admin Email', _email, type: TextInputType.emailAddress),
          const SizedBox(height: 10),
          _field('Phone Number', _phone, type: TextInputType.phone),
          const SizedBox(height: 10),
          _passwordField(),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {TextInputType? type}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted)),
      const SizedBox(height: 5),
      TextField(
        controller: ctrl,
        keyboardType: type,
        readOnly: true,
        style: const TextStyle(fontSize: 13, color: AppColors.text),
        decoration: _deco(),
      ),
    ],
  );

  Widget _passwordField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Password', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.muted)),
      const SizedBox(height: 5),
      TextField(
        key: const ValueKey('counter_admin_password_field'),
        controller: _pass,
        obscureText: _obscure,
        readOnly: true,
        style: const TextStyle(fontSize: 13, color: AppColors.text),
        decoration: _deco(
          suffix: IconButton(
            tooltip: _obscure ? 'Show password' : 'Hide password',
            onPressed: _togglePasswordVisibility,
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
