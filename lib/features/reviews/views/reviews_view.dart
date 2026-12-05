// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'reviews_widgets.dart';

class ReviewsView extends StatefulWidget {
  const ReviewsView({super.key});
  @override
  State<ReviewsView> createState() => _ReviewsViewState();
}

class _ReviewsViewState extends State<ReviewsView> {
  final _reviews = <Map<String, String>>[
    {
      'name': 'Raihan Islam \u00B7 Premier AC',
      'rating': '5.0',
      'message': 'On-time departure from Dhaka, smooth AC and clean seats.',
      'status': 'Published',
    },
    {
      'name': 'Nusrat Jahan \u00B7 AC Sleeper',
      'rating': '4.8',
      'message': "Comfortable sleeper berth on the Cox's Bazar night coach.",
      'status': 'Published',
    },
  ];
  final _hotline = TextEditingController(text: '+880 1812 345678');
  final _email = TextEditingController(text: 'support@raibus.com');
  bool _saved = false;

  @override
  void dispose() {
    _hotline.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reviews & App Support',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Moderate passenger ratings and update the 24/7 support contact details displayed in the Rai Bus app.',
          style: TextStyle(fontSize: 14, color: AppColors.muted),
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final reviewCards = Column(
              children: [
                for (int i = 0; i < _reviews.length; i++) ...[
                  ReviewModerationCard(
                    item: _reviews[i],
                    onToggle: () => setState(() {
                      _reviews[i]['status'] =
                          _reviews[i]['status'] == 'Published'
                          ? 'Hidden'
                          : 'Published';
                    }),
                  ),
                  if (i < _reviews.length - 1) const SizedBox(height: 14),
                ],
              ],
            );
            final supportForm = SupportSettingsCard(
              hotline: _hotline,
              email: _email,
              saved: _saved,
              onSave: () => setState(() => _saved = true),
            );

            if (constraints.maxWidth < 900) {
              return Column(
                children: [
                  reviewCards,
                  const SizedBox(height: 16),
                  supportForm,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: reviewCards),
                const SizedBox(width: 16),
                Expanded(flex: 5, child: supportForm),
              ],
            );
          },
        ),
      ],
    );
  }
}
