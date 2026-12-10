// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class ReviewModerationCard extends StatelessWidget {
  const ReviewModerationCard({super.key, required this.item});
  final Map<String, String> item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item['name']!,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              Text(
                '${item['rating']} ★',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '“${item['message']}”',
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item['date'] ?? '',
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class ReviewPanel extends StatelessWidget {
  const ReviewPanel({super.key, required this.bus});
  final Map<String, dynamic> bus;

  @override
  Widget build(BuildContext context) {
    final reviews = bus['reviews'] as List<Map<String, String>>;
    final panelHeight = (MediaQuery.sizeOf(context).height - 180)
        .clamp(320.0, 900.0)
        .toDouble();
    return SizedBox(
      height: panelHeight,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  const Icon(
                    Icons.directions_bus,
                    size: 20,
                    color: AppColors.amber,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bus['name'] as String,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        Text(
                          '${bus['route']} · ${reviews.length} Passenger Reviews',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _RatingPill(rating: bus['rating'] as String),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.outlineVariant),
            Expanded(
              child: reviews.isEmpty
                  ? const Center(child: Text('No reviews yet.'))
                  : ListView.separated(
                      primary: false,
                      itemCount: reviews.length,
                      itemBuilder: (context, index) =>
                          ReviewModerationCard(item: reviews[index]),
                      separatorBuilder: (context, index) => const Divider(
                        height: 1,
                        color: AppColors.outlineVariant,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingPill extends StatelessWidget {
  const _RatingPill({required this.rating});
  final String rating;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: AppColors.amber.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      '$rating ★',
      style: const TextStyle(
        fontSize: 12,
        color: AppColors.amber,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
