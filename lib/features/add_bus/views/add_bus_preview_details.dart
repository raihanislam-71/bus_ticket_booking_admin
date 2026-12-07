// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class AddBusPreviewDetails extends StatelessWidget {
  const AddBusPreviewDetails({
    super.key,
    required this.fromCity,
    required this.toCity,
    required this.depArr,
    required this.durDist,
    required this.boarding,
    required this.dropoff,
    required this.stops,
    required this.features,
  });

  final String fromCity, toCity, depArr, durDist;
  final String boarding, dropoff, stops;
  final List<String> features;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _RoutePreviewPoint(
                      city: fromCity.isEmpty ? 'From city' : fromCity,
                      time: _timeAt(depArr, 0),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        if (_durPart(durDist, 0).isNotEmpty)
                          Text(
                            _durPart(durDist, 0),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                        const Icon(
                          Icons.arrow_right_alt,
                          size: 22,
                          color: AppColors.blue,
                        ),
                        if (_durPart(durDist, 1).isNotEmpty)
                          Text(
                            _durPart(durDist, 1),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: _RoutePreviewPoint(
                      city: toCity.isEmpty ? 'To city' : toCity,
                      time: _timeAt(depArr, 1),
                      alignEnd: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _PreviewPointBox(label: 'Boarding:', value: boarding),
        const SizedBox(height: 8),
        _PreviewPointBox(label: 'Drop-off:', value: dropoff),
        const SizedBox(height: 8),
        _PreviewPointBox(
          label: 'Stops:',
          value: stops.trim().isEmpty ? 'Direct (No stops)' : stops,
        ),
        const SizedBox(height: 14),
        const Text(
          'Bus features',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final feat in features)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  feat,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

String _timeAt(String value, int index) {
  final parts = value.split('→').map((part) => part.trim()).toList();
  return index < parts.length ? parts[index] : '';
}

String _durPart(String value, int index) {
  final parts = value.split('·').map((part) => part.trim()).toList();
  return index < parts.length ? parts[index] : '';
}

class _RoutePreviewPoint extends StatelessWidget {
  const _RoutePreviewPoint({
    required this.city,
    required this.time,
    this.alignEnd = false,
  });
  final String city, time;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: alignEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      Text(
        city,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
      ),
      Text(time, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
    ],
  );
}

class _PreviewPointBox extends StatelessWidget {
  const _PreviewPointBox({required this.label, required this.value});
  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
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
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontSize: 13, color: AppColors.text),
          ),
        ],
      ),
    );
  }
}
