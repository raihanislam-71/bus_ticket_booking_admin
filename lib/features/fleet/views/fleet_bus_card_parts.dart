// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class FleetInfoPill extends StatelessWidget {
  const FleetInfoPill({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: AppColors.raised,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(
        color: AppColors.outlineVariant.withValues(alpha: 0.6),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.blue),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.text,
          ),
        ),
      ],
    ),
  );
}

class FleetRouteBlock extends StatelessWidget {
  const FleetRouteBlock({
    super.key,
    required this.route,
    required this.metaText,
  });

  final String route;
  final String metaText;

  @override
  Widget build(BuildContext context) {
    final parts = route.split(RegExp(r'\s*(?:\u2192|->)\s*'));
    final hasPair = parts.length >= 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.location_on, size: 18, color: AppColors.blue),
            const SizedBox(width: 8),
            Expanded(
              child: hasPair
                  ? Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Text(
                          parts.first.trim(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward,
                          size: 16,
                          color: AppColors.blue,
                        ),
                        Text(
                          parts.last.trim(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      route,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(
              Icons.edit_road_outlined,
              size: 15,
              color: AppColors.outline,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                metaText,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class FleetNextTripBlock extends StatelessWidget {
  const FleetNextTripBlock({super.key, required this.tripLabel});

  final String tripLabel;

  @override
  Widget build(BuildContext context) {
    final value = tripLabel.startsWith('Next Trip: ')
        ? tripLabel.substring('Next Trip: '.length)
        : tripLabel;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(
            Icons.calendar_month_outlined,
            size: 17,
            color: AppColors.blue,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Next Trip:',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class FleetCardFooter extends StatelessWidget {
  const FleetCardFooter({
    super.key,
    required this.empty,
    required this.booked,
    required this.preBooked,
    required this.active,
  });

  final int empty;
  final int booked;
  final int preBooked;
  final bool active;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final stats = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.groups_outlined, size: 17, color: AppColors.blue),
          const SizedBox(width: 8),
          Flexible(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.muted,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
                children: [
                  _boldNum('$empty '),
                  const TextSpan(text: 'Empty  \u00B7  '),
                  _boldNum('$booked '),
                  const TextSpan(text: 'Booked  \u00B7  '),
                  _boldNum('$preBooked '),
                  const TextSpan(text: 'Pre-booked'),
                ],
              ),
            ),
          ),
        ],
      );
      final action = Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.blue : AppColors.outlineVariant,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              active ? 'Inspecting' : 'View Seats',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward, size: 14, color: Colors.white),
          ],
        ),
      );

      if (constraints.maxWidth < 520) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            stats,
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerRight, child: action),
          ],
        );
      }
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: stats),
          const SizedBox(width: 10),
          action,
        ],
      );
    },
  );

  TextSpan _boldNum(String text) => TextSpan(
    text: text,
    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.text),
  );
}
