// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'no_scrollbar_behavior.dart';

class ReviewModerationCard extends StatelessWidget {
  const ReviewModerationCard({super.key, required this.item});

  final Map<String, String> item;

  @override
  Widget build(BuildContext context) {
    final name = item['name'] ?? '';
    final message = item['message'] ?? '';
    final rating = item['rating'] ?? '0';
    final date = item['date'] ?? '';

    return Padding(
      padding: const EdgeInsets.all(6),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
                border: Border.all(
                  color: AppColors.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: const Icon(
                Icons.person,
                size: 20,
                color: AppColors.blueLight,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      Text(
                        rating,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.amber,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.star, size: 15, color: AppColors.amber),
                    ],
                  ),
                  if (message.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      '“$message”',
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        fontStyle: FontStyle.italic,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                  if (date.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(6, 4, 6, 12),
            child: Text(
              'Reviews',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),
          Expanded(
            child: reviews.isEmpty
                ? const Center(
                    child: Text(
                      'No reviews yet.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  )
                : ScrollConfiguration(
                    behavior: const NoScrollbarBehavior(),
                    child: ListView.builder(
                      primary: false,
                      padding: const EdgeInsets.only(bottom: 12),
                      itemCount: reviews.length,
                      itemBuilder: (context, index) =>
                          ReviewModerationCard(item: reviews[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
