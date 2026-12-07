// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../admin/controllers/admin_controller.dart';

const List<String> _commonStopPlaces = [
  'Savar', 'Nabinagar', 'Chandra', 'Tangail', 'Elenga', 'Sirajganj',
  'Bogura', 'Natore', 'Rajshahi', 'Cumilla', 'Daudkandi', 'Chandina',
  'Feni', 'Mirsarai', 'Sitakunda', 'Bhatiary', 'Lohagara', 'Chakaria',
  'Cox\'s Bazar', 'Ramu', 'Bhairab', 'Narsingdi', 'Brahmanbaria',
  'Habiganj', 'Moulvibazar', 'Sreemangal', 'Sylhet', 'Mymensingh',
  'Jashore', 'Jhenaidah', 'Kushtia', 'Khulna', 'Faridpur', 'Madaripur',
  'Barishal', 'Patuakhali', 'Rangpur', 'Dinajpur', 'Noakhali',
];

const List<String> _commonTerminals = [
  'Gabtoli Bus Terminal, Dhaka',
  'Sayedabad Bus Terminal, Dhaka',
  'Mohakhali Bus Terminal, Dhaka',
  'Kalyanpur Counter, Dhaka',
  'Abdullahpur Counter, Dhaka',
  'Fakirapool Counter, Dhaka',
  'Arambagh Counter, Dhaka',
  'Savar Bus Stand',
  'Dampara Bus Stand, Chattogram',
  'GEC Circle, Chattogram',
  'AK Khan Gate, Chattogram',
  'Oxygen Mor, Chattogram',
  'Kadamtali, Chattogram',
  'Baddarhat, Chattogram',
  'Kalatoli Dolphin Mor, Cox\'s Bazar',
  'Kolatoli Bus Stand, Cox\'s Bazar',
  'Kodomtoli Terminal, Sylhet',
  'Humayun Rashid Chattar, Sylhet',
  'Shiroil Bus Terminal, Rajshahi',
  'Sonadanga Bus Terminal, Khulna',
  'Nathullabad Terminal, Barishal',
  'Kamarpara Terminal, Rangpur',
  'Poduar Bazar Bishwa Road, Cumilla',
  'Mohipal Bus Stand, Feni',
];

class PlaceAutocompleteField extends StatefulWidget {
  const PlaceAutocompleteField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.multiValue = false,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final bool multiValue;

  @override
  State<PlaceAutocompleteField> createState() => _PlaceAutocompleteFieldState();
}

class _PlaceAutocompleteFieldState extends State<PlaceAutocompleteField> {
  final FocusNode _focusNode = FocusNode();
  String _lastText = '';

  @override
  void initState() {
    super.initState();
    _lastText = widget.controller.text;
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  List<String> _suggestions() {
    if (widget.multiValue) {
      return _commonStopPlaces;
    }
    final set = <String>{..._commonTerminals};
    if (Get.isRegistered<AdminController>()) {
      for (final bus in Get.find<AdminController>().buses) {
        if (bus.boardingPoint.trim().isNotEmpty) {
          set.add(bus.boardingPoint.trim());
        }
        if (bus.dropoffPoint.trim().isNotEmpty) {
          set.add(bus.dropoffPoint.trim());
        }
      }
    }
    return set.toList();
  }

  String _activeToken(String fullText) {
    if (!widget.multiValue) return fullText.trim();
    final parts = fullText.split(RegExp(r'→|,'));
    return parts.last.trim();
  }

  void _applySelection(String picked) {
    if (!widget.multiValue) {
      widget.controller.text = picked;
      widget.controller.selection = TextSelection.collapsed(
        offset: widget.controller.text.length,
      );
      widget.onChanged();
      return;
    }
    final parts = _lastText.split(RegExp(r'→|,'));
    final prefix = parts.length > 1
        ? parts
              .sublist(0, parts.length - 1)
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList()
        : <String>[];
    if (!prefix.contains(picked)) {
      prefix.add(picked);
    }
    final nextText = '${prefix.join(' → ')} → ';
    _lastText = nextText;
    widget.controller.text = nextText;
    widget.controller.selection = TextSelection.collapsed(
      offset: nextText.length,
    );
    _focusNode.requestFocus();
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 6),
        RawAutocomplete<String>(
          textEditingController: widget.controller,
          focusNode: _focusNode,
          optionsBuilder: (value) {
            final query = _activeToken(value.text).toLowerCase();
            final all = _suggestions();
            if (query.isEmpty) return all.take(6);
            return all.where((s) => s.toLowerCase().contains(query)).take(8);
          },
          onSelected: _applySelection,
          fieldViewBuilder: (context, ctrl, focus, onSubmit) => TextField(
            controller: ctrl,
            focusNode: focus,
            onChanged: (v) {
              _lastText = v;
              widget.onChanged();
            },
            onSubmitted: (_) => onSubmit(),
            style: const TextStyle(fontSize: 14, color: AppColors.text),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surface,
              isDense: true,
              hintText: widget.multiValue
                  ? 'Type stop name'
                  : 'Type to see place suggestions',
              hintStyle: const TextStyle(fontSize: 12, color: AppColors.muted),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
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
            ),
          ),
          optionsViewBuilder: (context, onSelected, options) => Align(
            alignment: Alignment.topLeft,
            child: Material(
              color: AppColors.card,
              elevation: 6,
              borderRadius: BorderRadius.circular(8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: 220,
                  maxWidth: 420,
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, i) {
                    final option = options.elementAt(i);
                    final highlighted =
                        AutocompleteHighlightedOption.of(context) == i;
                    return ListTile(
                      dense: true,
                      tileColor: highlighted
                          ? AppColors.blue.withValues(alpha: 0.2)
                          : null,
                      leading: const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: AppColors.blue,
                      ),
                      title: Text(
                        option,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.text,
                        ),
                      ),
                      onTap: () => onSelected(option),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
