import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'coupon_form_fields.dart';

class CouponCampaignField extends StatelessWidget {
  const CouponCampaignField({
    super.key,
    required this.customName,
    required this.onCustomChanged,
    required this.onSuggestionSelected,
  });

  static const options = [
    'Eid-ul-Fitr',
    'Eid-ul-Azha',
    'Pohela Boishakh',
    'Winter Festival',
    'Victory Day',
    'Flash Sale',
    'New User',
  ];

  final TextEditingController customName;
  final VoidCallback onCustomChanged;
  final ValueChanged<String> onSuggestionSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Campaign Name',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: customName,
          onChanged: (_) => onCustomChanged(),
          style: const TextStyle(fontSize: 13, color: AppColors.text),
          decoration: couponFieldDecoration(hint: 'Enter campaign name')
              .copyWith(
                suffixIcon: PopupMenuButton<String>(
                  tooltip: 'Choose a campaign',
                  icon: const Icon(Icons.arrow_drop_down),
                  itemBuilder: (context) => [
                    ...options.map(
                      (option) =>
                          PopupMenuItem(value: option, child: Text(option)),
                    ),
                  ],
                  onSelected: (option) {
                    customName.text = option;
                    onSuggestionSelected(option);
                  },
                ),
              ),
        ),
      ],
    );
  }
}
