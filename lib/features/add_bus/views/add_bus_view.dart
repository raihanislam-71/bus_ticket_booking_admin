// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../admin/controllers/admin_controller.dart';
import 'add_bus_actions.dart';
import 'add_bus_form.dart';
import 'add_bus_form_sections.dart';
import 'add_bus_header.dart';
import 'add_bus_layout_bar.dart';
import 'add_bus_preview_card.dart';

class AddBusView extends StatefulWidget {
  const AddBusView({super.key});

  @override
  State<AddBusView> createState() => _AddBusViewState();
}

class _AddBusViewState extends State<AddBusView> {
  final _name = TextEditingController();
  final _fare = TextEditingController();
  final _from = TextEditingController();
  final _to = TextEditingController();
  final _departure = TextEditingController();
  final _arrival = TextEditingController();
  final _duration = TextEditingController();
  final _distance = TextEditingController();
  final _discount = TextEditingController();
  final _boarding = TextEditingController();
  final _dropoff = TextEditingController();
  final _stops = TextEditingController();
  final _features = <String>{};
  String? _coachClass;
  int _seats = 0, _columns = 0, _lastRowSeats = 0;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _fare,
      _from,
      _to,
      _departure,
      _arrival,
      _duration,
      _distance,
      _discount,
      _boarding,
      _dropoff,
      _stops,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _refresh() => setState(() {});
  void _onColumnsChanged(int columns) {
    setState(() {
      _columns = columns;
      _lastRowSeats = columns == 3 ? 3 : 4;
      if (_seats > 0) {
        _seats = _fitSeatCount(_seats, columns, _lastRowSeats);
      }
    });
  }
  int _fitSeatCount(int seats, int columns, int lastRow) {
    final maxRows = ((52 - lastRow) / columns).floor();
    final fullRows = ((seats - lastRow) / columns).ceil().clamp(4, maxRows);
    return fullRows * columns + lastRow;
  }
  String get _previewFare {
    final original = int.tryParse(_fare.text.trim());
    final discount = int.tryParse(_discount.text.trim());
    if (original != null && discount != null && discount > 0) {
      return (original - discount).clamp(0, original).toString();
    }
    return _fare.text;
  }

  String _joinFields(String first, String second, String separator) =>
      [first.trim(), second.trim()]
          .where((value) => value.isNotEmpty)
          .join(separator);

  void _changeLastRow(int value) {
    setState(() {
      _lastRowSeats = value;
      if (_seats > 0 && _columns > 0) {
        _seats = _fitSeatCount(_seats, _columns, value);
      }
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AddBusHeader(onBack: () => Get.find<AdminController>().go('fleet')),
      const SizedBox(height: 22),
      LayoutBuilder(
        builder: (context, constraints) {
          final form = _buildForm();
          final preview = AddBusPreviewCard(
            busName: _name.text,
            coachClass: _coachClass ?? '',
            price: _previewFare,
            originalPrice: _fare.text,
            discount: _discount.text,
            fromCity: _from.text,
            toCity: _to.text,
            depArr: _joinFields(_departure.text, _arrival.text, ' → '),
            durDist: _joinFields(_duration.text, _distance.text, ' · '),
            boarding: _boarding.text,
            dropoff: _dropoff.text,
            stops: _stops.text,
            features: _features.toList(),
          );
          if (constraints.maxWidth < 940) {
            return Column(
              children: [form, const SizedBox(height: 18), preview],
            );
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

  Widget _buildForm() => AddBusForm(
    identityFields: AddBusIdentityFields(
      name: _name,
      fare: _fare,
      discount: _discount,
      coachClass: _coachClass,
      onClassChanged: (value) => setState(() => _coachClass = value),
      onChanged: _refresh,
    ),
    routeFields: AddBusRouteFields(
      from: _from,
      to: _to,
      departure: _departure,
      arrival: _arrival,
      duration: _duration,
      distance: _distance,
      boarding: _boarding,
      dropoff: _dropoff,
      stops: _stops,
      onChanged: _refresh,
    ),
    layoutSection: AddBusLayoutSection(
      activeFeatures: _features,
      onToggleFeature: (feature) => setState(
        () => _features.contains(feature)
            ? _features.remove(feature)
            : _features.add(feature),
      ),
      seats: _seats,
      onSeatsChanged: (value) => setState(
        () => _seats = _columns > 0 && _lastRowSeats > 0
            ? _fitSeatCount(value, _columns, _lastRowSeats)
            : value,
      ),
      columns: _columns,
      onColumnsChanged: _onColumnsChanged,
      lastRowSeats: _lastRowSeats,
      onLastRowChanged: _changeLastRow,
    ),
    onPublish: _publish,
  );

  void _publish() => publishBus(
    name: _name.text,
    from: _from.text,
    to: _to.text,
    fare: _fare.text,
    originalFare: _fare.text,
    discount: _discount.text,
    depArr: _joinFields(_departure.text, _arrival.text, ' → '),
    durDist: _joinFields(_duration.text, _distance.text, ' · '),
    seats: _seats,
    columns: _columns,
    lastRowSeats: _lastRowSeats,
    coachClass: _coachClass ?? '',
    features: _features.toList(),
    boardingPoint: _boarding.text,
    dropoffPoint: _dropoff.text,
  );
}
