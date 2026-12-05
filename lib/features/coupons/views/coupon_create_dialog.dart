// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CouponCreateDialog extends StatefulWidget {
  const CouponCreateDialog({super.key, required this.onPublish});
  final ValueChanged<Map<String, String>> onPublish;
  @override
  State<CouponCreateDialog> createState() => _CouponCreateDialogState();
}

class _CouponCreateDialogState extends State<CouponCreateDialog> {
  final _code = TextEditingController();
  final _value = TextEditingController(text: '100');
  String _campaign = 'Winter Festival';
  String _type = 'Flat (\u09F3)';
  @override
  void dispose() {
    _code.dispose();
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Create new coupon'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _code,
            decoration: const InputDecoration(labelText: 'Coupon code'),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _campaign,
            items: [
              'Eid-ul-Fitr',
              'Eid-ul-Azha',
              'Pohela Boishakh',
              'Winter Festival',
              'Victory Day',
              'Flash Sale',
              'New User',
            ].map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(),
            onChanged: (v) => setState(() => _campaign = v ?? _campaign),
            decoration: const InputDecoration(labelText: 'Campaign'),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _type,
            items: [
              'Flat (\u09F3)',
              'Percent (%)',
            ].map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(),
            onChanged: (v) => setState(() => _type = v ?? _type),
            decoration: const InputDecoration(labelText: 'Discount type'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _value,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Discount value'),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: Get.back, child: const Text('Cancel')),
      FilledButton(onPressed: _publish, child: const Text('Publish')),
    ],
  );

  void _publish() {
    if (_code.text.trim().isEmpty) {
      Get.snackbar('Coupon code required', 'Enter a code before publishing.');
      return;
    }
    final code = _code.text.trim().toUpperCase();
    widget.onPublish({
      'code': code,
      'campaign': _campaign,
      'discount':
          '${_value.text} ${_type.startsWith('Flat') ? '\u09F3 Off' : '% Off'}',
      'usage': '0 / 500 used',
      'status': 'Active',
    });
    Get.back();
    Get.snackbar('Coupon published', '$code is ready to use.');
  }
}
