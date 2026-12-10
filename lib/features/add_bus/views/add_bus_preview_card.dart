// ignore_for_file: deprecated_member_use
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'add_bus_preview_details.dart';
import 'add_bus_seat_preview.dart';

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
    required this.seats,
    required this.columns,
    required this.lastRowSeats,
    this.imageBytes,
    this.imageUrl = '',
  });

  final String busName, coachClass, price, originalPrice, discount;
  final String fromCity, toCity, depArr, durDist;
  final String boarding, dropoff, stops;
  final List<String> features;
  final int seats, columns, lastRowSeats;
  final Uint8List? imageBytes;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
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
          _buildDetailsCard(),
          const SizedBox(height: 16),
          const Text(
            'SEAT LAYOUT PREVIEW',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 10),
          AddBusSeatPreview(
            seats: seats,
            columns: columns,
            lastRowSeats: lastRowSeats,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard() {
    final amount = int.tryParse(discount.trim());
    final showDiscount = amount != null && amount > 0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageBytes != null || imageUrl.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxHeight: 200),
                color: AppColors.card,
                child: imageBytes != null
                    ? Image.memory(imageBytes!, fit: BoxFit.contain)
                    : Image.network(
                        imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.muted,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          Text(
            busName.isEmpty ? 'Bus name' : busName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '\u2605 New Coach (0 ratings)',
            style: TextStyle(fontSize: 12, color: AppColors.amber),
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
    );
  }
}
