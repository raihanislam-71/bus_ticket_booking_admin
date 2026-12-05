// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'add_bus_district_picker.dart';
import 'add_bus_fields.dart';
import 'add_bus_header.dart';

class AddBusIdentityFields extends StatelessWidget {
  const AddBusIdentityFields({
    super.key,
    required this.name,
    required this.fare,
    required this.discount,
    required this.coachClass,
    required this.onClassChanged,
    required this.onChanged,
  });

  final TextEditingController name, fare, discount;
  final String? coachClass;
  final ValueChanged<String?> onClassChanged;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _SectionTitle('1. Coach Identity & Fare'),
      const SizedBox(height: 14),
      StitchTwoCol(
        left: StitchInputField(
          label: 'Bus Name',
          controller: name,
          onChanged: onChanged,
        ),
        right: StitchClassDropdown(
          value: coachClass,
          onChanged: onClassChanged,
        ),
      ),
      const SizedBox(height: 12),
      StitchTwoCol(
        left: StitchInputField(
          label: 'Price per Seat / Original Price (৳)',
          controller: fare,
          onChanged: onChanged,
          number: true,
        ),
        right: StitchInputField(
          label: 'Discount Amount (৳, optional)',
          controller: discount,
          onChanged: onChanged,
          number: true,
        ),
      ),
    ],
  );
}

class AddBusRouteFields extends StatelessWidget {
  const AddBusRouteFields({
    super.key,
    required this.from,
    required this.to,
    required this.departure,
    required this.arrival,
    required this.duration,
    required this.distance,
    required this.boarding,
    required this.dropoff,
    required this.stops,
    required this.onChanged,
  });

  final TextEditingController from, to, departure, arrival;
  final TextEditingController duration, distance, boarding, dropoff, stops;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _SectionTitle('2. Route, Terminals & Stops'),
      const SizedBox(height: 14),
      StitchTwoCol(
        left: DistrictPickerField(
          label: 'From City',
          controller: from,
          onChanged: onChanged,
        ),
        right: DistrictPickerField(
          label: 'To City',
          controller: to,
          onChanged: onChanged,
        ),
      ),
      const SizedBox(height: 12),
      StitchTwoCol(
        left: StitchInputField(
          label: 'Departure time',
          controller: departure,
          onChanged: onChanged,
        ),
        right: StitchInputField(
          label: 'Arrival time',
          controller: arrival,
          onChanged: onChanged,
        ),
      ),
      const SizedBox(height: 12),
      StitchTwoCol(
        left: StitchInputField(
          label: 'Duration',
          controller: duration,
          onChanged: onChanged,
        ),
        right: StitchInputField(
          label: 'Distance',
          controller: distance,
          onChanged: onChanged,
        ),
      ),
      const SizedBox(height: 12),
      StitchInputField(
        label: 'Boarding Point',
        controller: boarding,
        onChanged: onChanged,
      ),
      const SizedBox(height: 12),
      StitchInputField(
        label: 'Drop-off Point',
        controller: dropoff,
        onChanged: onChanged,
      ),
      const SizedBox(height: 12),
      StitchInputField(label: 'Stops', controller: stops, onChanged: onChanged),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: AppColors.text,
    ),
  );
}
