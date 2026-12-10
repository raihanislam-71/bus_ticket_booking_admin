// ignore_for_file: deprecated_member_use
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/services/admin_firestore_service.dart';
import '../../../core/services/cloudinary_service.dart';
import '../../../core/utils/bus_schedule_helper.dart';
import '../../../core/widgets/admin_widgets.dart';
import '../../admin/controllers/admin_controller.dart';
import '../../admin/models/bus_model.dart';
import 'add_bus_actions.dart';
import 'add_bus_form.dart';
import 'add_bus_form_sections.dart';
import 'add_bus_header.dart';
import 'add_bus_image_picker.dart';
import 'add_bus_layout_bar.dart';
import 'add_bus_preview_card.dart';
import 'add_bus_schedule_section.dart';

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
  String _depPeriod = 'AM';
  String _arrPeriod = 'AM';
  int _seats = 0, _targetSeats = 0, _columns = 0, _lastRowSeats = 0;
  int _scheduleIntervalDays = 1;
  int _advanceBookingDays = 15;
  DateTime _scheduleStartDate = DateTime.now();
  Uint8List? _imageBytes;
  String _imageFileName = '';
  String _existingImageUrl = '';
  BusModel? _editingBus;
  bool _isPublishing = false;

  @override
  void initState() {
    super.initState();
    final bus = Get.find<AdminController>().editingBus;
    if (bus != null) _populateFromBus(bus);
  }

  void _populateFromBus(BusModel bus) {
    _editingBus = bus;
    _name.text = bus.name;
    _fare.text = '${bus.originalFare ?? bus.fare}';
    if (bus.discountAmount != null && bus.discountAmount! > 0) {
      _discount.text = '${bus.discountAmount}';
    }
    _coachClass = bus.coachClass;
    final routeParts = bus.route.split(RegExp(r'\s*(?:→|->)\s*'));
    _from.text = routeParts.isNotEmpty ? routeParts.first.trim() : '';
    _to.text = routeParts.length > 1 ? routeParts.last.trim() : '';
    _splitTime(bus.departure, _departure, (p) => _depPeriod = p);
    _splitTime(bus.arrival, _arrival, (p) => _arrPeriod = p);
    _duration.text = bus.duration;
    _distance.text = bus.distance.replaceAll(
      RegExp(r'\s*km$', caseSensitive: false),
      '',
    );
    _boarding.text = bus.boardingPoint;
    _dropoff.text = bus.dropoffPoint;
    _features.addAll(bus.features);
    _seats = bus.seats;
    _targetSeats = bus.seats;
    _columns = bus.effectiveColumns;
    _lastRowSeats = bus.effectiveLastRowSeats;
    _scheduleIntervalDays = bus.scheduleIntervalDays;
    _advanceBookingDays = bus.advanceBookingDays;
    _scheduleStartDate =
        BusScheduleHelper.parseStorageDate(bus.scheduleStartDate) ??
        DateTime.now();
    _existingImageUrl = bus.imageUrl;
  }

  void _splitTime(
    String raw,
    TextEditingController ctrl,
    ValueChanged<String> setPeriod,
  ) {
    final match = RegExp(
      r'^\s*(.+?)\s*(AM|PM)\s*$',
      caseSensitive: false,
    ).firstMatch(raw);
    if (match != null) {
      ctrl.text = match.group(1)!.trim();
      setPeriod(match.group(2)!.toUpperCase());
    } else {
      ctrl.text = raw.trim();
    }
  }

  @override
  void dispose() {
    for (final c in [
      _name, _fare, _from, _to, _departure, _arrival,
      _duration, _distance, _discount, _boarding, _dropoff, _stops,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _refresh() => setState(() {});

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    final raw = await picked.readAsBytes();
    final compressed = CloudinaryService.compressImageBytes(raw);
    if (!mounted) return;
    setState(() {
      _imageBytes = compressed;
      _imageFileName = picked.name;
    });
  }

  void _onColumnsChanged(int columns) {
    setState(() {
      _columns = columns;
      _lastRowSeats = columns == 3 ? 3 : 4;
      if (_targetSeats > 0) {
        _seats = fitSeatCount(_targetSeats, columns, _lastRowSeats);
      }
    });
  }

  String get _previewFare {
    final original = int.tryParse(_fare.text.trim());
    final discount = int.tryParse(_discount.text.trim());
    if (original != null && discount != null && discount > 0) {
      return (original - discount).clamp(0, original).toString();
    }
    return _fare.text;
  }

  void _changeLastRow(int value) {
    setState(() {
      _lastRowSeats = value;
      if (_targetSeats > 0 && _columns > 0) {
        _seats = fitSeatCount(_targetSeats, _columns, value);
      }
    });
  }

  Future<void> _pickScheduleStartDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _scheduleStartDate.isBefore(today) ? today : _scheduleStartDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
    );
    if (picked != null) setState(() => _scheduleStartDate = picked);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AddBusHeader(
        isEditing: _editingBus != null,
        onBack: () => Get.find<AdminController>().go('fleet'),
      ),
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
            depArr: joinNonEmpty(
              formatTimeWithPeriod(_departure.text, _depPeriod),
              formatTimeWithPeriod(_arrival.text, _arrPeriod),
              ' → ',
            ),
            durDist:
                '${formatDuration(_duration.text)} · ${formatDistance(_distance.text)}',
            boarding: _boarding.text,
            dropoff: _dropoff.text,
            stops: _stops.text.trim().replaceAll(RegExp(r'\s*→\s*$'), ''),
            features: _features.toList(),
            seats: _seats,
            columns: _columns,
            lastRowSeats: _lastRowSeats,
            imageBytes: _imageBytes,
            imageUrl: _existingImageUrl,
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
    isPublishing: _isPublishing,
    isEditing: _editingBus != null,
    imageSection: AddBusImagePicker(
      imageBytes: _imageBytes,
      imageUrl: _existingImageUrl,
      fileName: _imageFileName,
      isUploading: _isPublishing,
      onPick: _pickImage,
      onClear: () => setState(() {
        _imageBytes = null;
        _imageFileName = '';
        _existingImageUrl = '';
      }),
    ),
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
      depPeriod: _depPeriod,
      arrPeriod: _arrPeriod,
      onDepPeriodChanged: (v) => setState(() => _depPeriod = v),
      onArrPeriodChanged: (v) => setState(() => _arrPeriod = v),
      onChanged: _refresh,
    ),
    scheduleSection: AddBusScheduleSection(
      intervalDays: _scheduleIntervalDays,
      advanceBookingDays: _advanceBookingDays,
      startDate: AdminFirestoreService.formatTravelDate(_scheduleStartDate),
      onIntervalChanged: (v) => setState(() => _scheduleIntervalDays = v),
      onAdvanceDaysChanged: (v) => setState(() => _advanceBookingDays = v),
      onPickStartDate: _pickScheduleStartDate,
    ),
    layoutSection: AddBusLayoutSection(
      activeFeatures: _features,
      onToggleFeature: (f) => setState(
        () => _features.contains(f) ? _features.remove(f) : _features.add(f),
      ),
      seats: _seats,
      onSeatsChanged: (v) => setState(() {
        final next = _columns > 0 && _lastRowSeats > 0
            ? fitSeatCount(v, _columns, _lastRowSeats)
            : v.clamp(0, 52);
        _seats = next;
        _targetSeats = next;
      }),
      columns: _columns,
      onColumnsChanged: _onColumnsChanged,
      lastRowSeats: _lastRowSeats,
      onLastRowChanged: _changeLastRow,
    ),
    onPublish: _publish,
  );

  Future<void> _publish() async {
    String imageUrl = _existingImageUrl;
    if (_imageBytes != null && !Get.testMode) {
      setState(() => _isPublishing = true);
      try {
        imageUrl = await CloudinaryService().uploadBusImage(
          _imageBytes!,
          fileName: _imageFileName.isEmpty ? 'bus_coach.jpg' : _imageFileName,
        );
      } catch (e) {
        if (mounted) setState(() => _isPublishing = false);
        final msg = e is FormatException ? e.message : e.toString();
        showAdminSnackbar('Image upload failed', msg, isError: true);
        return;
      }
      if (mounted) setState(() => _isPublishing = false);
    }
    publishBus(
      name: _name.text,
      from: _from.text,
      to: _to.text,
      fare: _fare.text,
      originalFare: _fare.text,
      discount: _discount.text,
      depArr: joinNonEmpty(
        formatTimeWithPeriod(_departure.text, _depPeriod),
        formatTimeWithPeriod(_arrival.text, _arrPeriod),
        ' → ',
      ),
      durDist:
          '${formatDuration(_duration.text)} · ${formatDistance(_distance.text)}',
      seats: _seats,
      columns: _columns,
      lastRowSeats: _lastRowSeats,
      coachClass: _coachClass ?? '',
      features: _features.toList(),
      boardingPoint: _boarding.text,
      dropoffPoint: _dropoff.text,
      imageUrl: imageUrl,
      scheduleIntervalDays: _scheduleIntervalDays,
      scheduleStartDate:
          AdminFirestoreService.formatTravelDate(_scheduleStartDate),
      advanceBookingDays: _advanceBookingDays,
      editingBusId: _editingBus?.id,
      isActive: _editingBus?.isActive ?? true,
    );
  }
}
