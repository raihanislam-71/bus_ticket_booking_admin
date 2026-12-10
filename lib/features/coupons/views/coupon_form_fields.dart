// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

Widget couponPair(Widget left, Widget right) => Row(
  children: [
    Expanded(child: left),
    const SizedBox(width: 10),
    Expanded(child: right),
  ],
);

Widget couponInput(
  String label,
  TextEditingController controller, {
  String? hint,
  bool number = false,
  bool readOnly = false,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: AppColors.muted,
      ),
      overflow: TextOverflow.ellipsis,
    ),
    const SizedBox(height: 5),
    TextField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: number ? TextInputType.number : null,
      style: const TextStyle(fontSize: 13, color: AppColors.text),
      decoration: couponFieldDecoration(hint: hint),
    ),
  ],
);

Widget couponDropdown(
  String label,
  String value,
  List<String> items,
  ValueChanged<String> onChanged,
) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: AppColors.muted,
      ),
      overflow: TextOverflow.ellipsis,
    ),
    const SizedBox(height: 5),
    DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      items: items
          .map(
            (item) => DropdownMenuItem(
              value: item,
              child: Text(item, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (next) => onChanged(next ?? value),
      decoration: couponFieldDecoration(),
    ),
  ],
);

InputDecoration couponFieldDecoration({String? hint}) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(color: AppColors.outline),
  filled: true,
  fillColor: AppColors.surface,
  isDense: true,
  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: AppColors.outlineVariant),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: AppColors.outlineVariant),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: AppColors.blue),
  ),
);

class CouponSectionLabel extends StatelessWidget {
  const CouponSectionLabel({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: AppColors.amber,
    ),
  );
}
