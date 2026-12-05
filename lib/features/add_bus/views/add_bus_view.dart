// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';
import 'add_bus_actions.dart';
import 'add_bus_fields.dart';
import 'add_bus_header.dart';
import 'add_bus_layout_bar.dart';
import 'add_bus_preview_card.dart';

class AddBusView extends StatefulWidget {
  const AddBusView({super.key});
  @override
  State<AddBusView> createState() => _AddBusViewState();
}

class _AddBusViewState extends State<AddBusView> {
  final _name = TextEditingController(text: 'Rai Bus Premier AC');
  final _fare = TextEditingController(text: '750');
  final _origFare = TextEditingController(text: '900');
  final _from = TextEditingController(text: 'Dhaka');
  final _to = TextEditingController(text: 'Chittagong');
  final _depArr = TextEditingController(text: '08:00 AM \u2192 02:30 PM');
  final _durDist = TextEditingController(text: '6h 30m \u00B7 410 km');
  final _boarding = TextEditingController(text: 'Dhaka \u2013 Gabtoli Bus Terminal');
  final _dropoff = TextEditingController(text: 'Chattogram \u2013 Dampara Bus Terminal');
  final _stops = TextEditingController(text: 'Cumilla - Feni');
  final _features = <String>{'AC', 'WIFI', 'Comfortable'};
  String _coachClass = 'AC';
  int _seats = 32, _columns = 4, _lastRowSeats = 4;

  @override
  void dispose() {
    for (final c in [_name, _fare, _origFare, _from, _to, _depArr, _durDist, _boarding, _dropoff, _stops]) {
      c.dispose();
    }
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _onColumnsChanged(int col) {
    setState(() {
      _columns = col;
      _lastRowSeats = col == 3 ? _lastRowSeats.clamp(3, 4) : _lastRowSeats.clamp(4, 5);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AddBusHeader(onBack: () => Get.find<AdminController>().go('fleet')),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final form = _buildForm();
            final preview = AddBusPreviewCard(
              busName: _name.text,
              coachClass: _coachClass,
              price: _fare.text,
              originalPrice: _origFare.text,
              fromCity: _from.text,
              toCity: _to.text,
              depArr: _depArr.text,
              durDist: _durDist.text,
              boarding: _boarding.text,
              dropoff: _dropoff.text,
              stops: _stops.text,
              features: _features.toList(),
            );
            if (constraints.maxWidth < 940) {
              return Column(children: [form, const SizedBox(height: 18), preview]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: form),
                const SizedBox(width: 20),
                Expanded(flex: 5, child: preview),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildForm() {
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
          const Text('1. Coach Identity & Fare', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.text)),
          const SizedBox(height: 14),
          StitchTwoCol(
            left: StitchInputField(label: 'Bus Name', controller: _name, onChanged: _refresh),
            right: StitchClassDropdown(value: _coachClass, onChanged: (v) => setState(() => _coachClass = v)),
          ),
          const SizedBox(height: 12),
          StitchTwoCol(
            left: StitchInputField(label: 'Price per Seat (\u09F3)', controller: _fare, onChanged: _refresh, number: true),
            right: StitchInputField(label: 'Original Price (\u09F3)', controller: _origFare, onChanged: _refresh, number: true),
          ),
          const Divider(height: 32, color: AppColors.outlineVariant),
          const Text('2. Route, Terminals & Stops', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.text)),
          const SizedBox(height: 14),
          StitchTwoCol(
            left: StitchInputField(label: 'From City', controller: _from, onChanged: _refresh),
            right: StitchInputField(label: 'To City', controller: _to, onChanged: _refresh),
          ),
          const SizedBox(height: 12),
          StitchTwoCol(
            left: StitchInputField(label: 'Departs \u00B7 Arrives', controller: _depArr, onChanged: _refresh),
            right: StitchInputField(label: 'Duration \u00B7 Distance', controller: _durDist, onChanged: _refresh),
          ),
          const SizedBox(height: 12),
          StitchInputField(label: 'Boarding Point', controller: _boarding, onChanged: _refresh),
          const SizedBox(height: 12),
          StitchInputField(label: 'Drop-off Point', controller: _dropoff, onChanged: _refresh),
          const SizedBox(height: 12),
          StitchInputField(label: 'Stops', controller: _stops, onChanged: _refresh),
          const Divider(height: 32, color: AppColors.outlineVariant),
          AddBusLayoutSection(
            activeFeatures: _features,
            onToggleFeature: (f) => setState(() => _features.contains(f) ? _features.remove(f) : _features.add(f)),
            seats: _seats,
            onSeatsChanged: (s) => setState(() => _seats = s),
            columns: _columns,
            onColumnsChanged: _onColumnsChanged,
            lastRowSeats: _lastRowSeats,
            onLastRowChanged: (l) => setState(() => _lastRowSeats = l),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () => publishBus(
                name: _name.text,
                from: _from.text,
                to: _to.text,
                fare: _fare.text,
                originalFare: _origFare.text,
                depArr: _depArr.text,
                durDist: _durDist.text,
                seats: _seats,
                columns: _columns,
                lastRowSeats: _lastRowSeats,
                coachClass: _coachClass,
                features: _features.toList(),
                boardingPoint: _boarding.text,
                dropoffPoint: _dropoff.text,
              ),
              icon: const Icon(Icons.publish, size: 18),
              label: const Text('Create & Publish Bus'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: AppColors.text,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
