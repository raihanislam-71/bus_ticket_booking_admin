// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'add_bus_district_picker.dart';
import 'add_bus_fields.dart';
import 'add_bus_header.dart';
import 'add_bus_place_autocomplete.dart';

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
    required this.depPeriod,
    required this.arrPeriod,
    required this.onDepPeriodChanged,
    required this.onArrPeriodChanged,
    required this.onChanged,
  });

  final TextEditingController from, to, departure, arrival;
  final TextEditingController duration, distance, boarding, dropoff, stops;
  final String depPeriod, arrPeriod;
  final ValueChanged<String> onDepPeriodChanged, onArrPeriodChanged;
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
          hintText: 'Enter departure time',
          onChanged: onChanged,
          suffix: _AmPmToggle(
            value: depPeriod,
            onChanged: onDepPeriodChanged,
          ),
        ),
        right: StitchInputField(
          label: 'Arrival time',
          controller: arrival,
          hintText: 'Enter arrival time',
          onChanged: onChanged,
          suffix: _AmPmToggle(
            value: arrPeriod,
            onChanged: onArrPeriodChanged,
          ),
        ),
      ),
      const SizedBox(height: 12),
      StitchTwoCol(
        left: StitchInputField(
          label: 'Duration (Hours)',
          controller: duration,
          hintText: 'Enter duration',
          onChanged: onChanged,
        ),
        right: StitchInputField(
          label: 'Distance (km)',
          controller: distance,
          hintText: 'Enter distance',
          number: true,
          onChanged: onChanged,
        ),
      ),
      const SizedBox(height: 12),
      PlaceAutocompleteField(
        label: 'Boarding Point',
        controller: boarding,
        onChanged: onChanged,
      ),
      const SizedBox(height: 12),
      PlaceAutocompleteField(
        label: 'Drop-off Point',
        controller: dropoff,
        onChanged: onChanged,
      ),
      const SizedBox(height: 12),
      PlaceAutocompleteField(
        label: 'Stops (optional)',
        controller: stops,
        onChanged: onChanged,
        multiValue: true,
      ),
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

class _AmPmToggle extends StatelessWidget {
  const _AmPmToggle({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final next = value == 'AM' ? 'PM' : 'AM';
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: InkWell(
            onTap: () => onChanged(next),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              width: 38,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.blue,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                value,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
