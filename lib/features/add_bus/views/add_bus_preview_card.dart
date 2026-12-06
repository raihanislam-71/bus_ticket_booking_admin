// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'add_bus_preview_details.dart';

class AddBusPreviewCard extends StatelessWidget {
  const AddBusPreviewCard({
    super.key,
    required this.busName,
    required this.coachClass,
    required this.price,
    required this.originalPrice,
    required this.discount,
    required this.fromCity,
    required this.toCity,
    required this.depArr,
    required this.durDist,
    required this.boarding,
    required this.dropoff,
    required this.stops,
    required this.features,
  });

  final String busName, coachClass, price, originalPrice, discount;
  final String fromCity, toCity, depArr, durDist;
  final String boarding, dropoff, stops;
  final List<String> features;

  @override
  Widget build(BuildContext context) {
    final amount = int.tryParse(discount.trim());
    final showDiscount = amount != null && amount > 0;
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'USER APP DETAILS PREVIEW',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                  color: AppColors.muted,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Live Sync',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  busName.isEmpty ? 'Bus name' : busName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      '\u2605 New Coach (0 ratings)',
                      style: TextStyle(fontSize: 12, color: AppColors.amber),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.raised,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        coachClass.isEmpty ? 'Coach class' : coachClass,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                    border: Border.symmetric(
                      horizontal: BorderSide(color: AppColors.outlineVariant),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Price per seat',
                        style: TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              price.isEmpty ? '—' : '\u09F3$price',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: AppColors.amber,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            if (showDiscount && originalPrice.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Text(
                                '\u09F3$originalPrice',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.outline,
                                  decoration: TextDecoration.lineThrough,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AddBusPreviewDetails(
                  fromCity: fromCity,
                  toCity: toCity,
                  depArr: depArr,
                  durDist: durDist,
                  boarding: boarding,
                  dropoff: dropoff,
                  stops: stops,
                  features: features,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
