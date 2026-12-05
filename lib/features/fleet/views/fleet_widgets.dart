// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';

class FleetLegend extends StatelessWidget {
  const FleetLegend(this.color, this.label, {super.key});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CircleAvatar(radius: 4, backgroundColor: color),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
    ],
  );
}

class AddBusDialog extends StatefulWidget {
  const AddBusDialog({super.key, required this.controller});
  final AdminController controller;
  @override
  State<AddBusDialog> createState() => _AddBusDialogState();
}

class _AddBusDialogState extends State<AddBusDialog> {
  final _name = TextEditingController();
  final _route = TextEditingController(text: 'Dhaka \u2192 Chittagong');
  final _fare = TextEditingController(text: '750');
  final _seats = TextEditingController(text: '32');
  @override
  void dispose() {
    _name.dispose();
    _route.dispose();
    _fare.dispose();
    _seats.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add coach'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _field(_name, 'Bus name'),
          _field(_route, 'Route'),
          _field(_fare, 'Fare (\u09F3)', number: true),
          _field(_seats, 'Seat count', number: true),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _add, child: const Text('Create coach')),
    ],
  );

  Widget _field(TextEditingController c, String label, {bool number = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          keyboardType: number ? TextInputType.number : null,
          decoration: InputDecoration(labelText: label),
        ),
      );
  void _add() {
    if (_name.text.trim().isEmpty) return;
    widget.controller.addBus(
      _name.text.trim(),
      _route.text.trim(),
      int.tryParse(_fare.text) ?? 0,
      int.tryParse(_seats.text) ?? 32,
    );
    Navigator.pop(context);
  }
}
