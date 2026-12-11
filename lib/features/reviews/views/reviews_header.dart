// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class ReviewsHeader extends StatelessWidget {
  const ReviewsHeader({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Reviews by Route',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
          letterSpacing: -0.2,
        ),
      ),
      SizedBox(height: 4),
      Text(
        'Select a bus to view detailed reviews and feedback from passengers.',
        style: TextStyle(fontSize: 13, color: AppColors.muted),
      ),
    ],
  );
}
