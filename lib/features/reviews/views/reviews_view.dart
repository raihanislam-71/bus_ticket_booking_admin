// ignore_for_file: deprecated_member_use
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/admin_config_firestore_service.dart';
import '../../admin/controllers/admin_controller.dart';
import '../../admin/models/bus_model.dart';
import 'reviews_bus_list.dart';
import 'reviews_widgets.dart';
import 'support_info_dialog.dart';

class ReviewsView extends StatefulWidget {
  const ReviewsView({super.key});
  @override
  State<ReviewsView> createState() => _ReviewsViewState();
}

class _ReviewsViewState extends State<ReviewsView> {
  final _service = AdminConfigFirestoreService();
  final _hotline = TextEditingController(text: '+880 1812 345678');
  final _email = TextEditingController(text: 'support@raibus.com');
  int _selectedBus = 0;
  final Map<String, List<Map<String, String>>> _reviewsCache = {};
  bool _loadingReviews = false;

  @override
  void initState() {
    super.initState();
    _loadSupport();
    _loadReviewsForCurrent();
  }

  Future<void> _loadSupport() async {
    if (Get.testMode) return;
    final data = await _service.fetchSupportSettings();
    if (!mounted || data == null) return;
    _hotline.text = (data['hotline'] as String?) ?? _hotline.text;
    _email.text = (data['email'] as String?) ?? _email.text;
  }

  Future<void> _loadReviewsForCurrent() async {
    if (Get.testMode) return;
    final buses = Get.find<AdminController>().buses;
    if (buses.isEmpty || _selectedBus >= buses.length) return;
    final bus = buses[_selectedBus];
    if (bus.id.isEmpty) return;
    setState(() => _loadingReviews = true);
    final raw = await _service.fetchBusReviews(bus.id);
    if (!mounted) return;
    _reviewsCache[bus.id] = raw.map((r) {
      final ts = r['createdAt'];
      final dt = ts is Timestamp ? ts.toDate() : DateTime.now();
      return {
        'name': (r['userName'] as String?) ?? 'Passenger',
        'rating': '${r['rating'] ?? 5}.0',
        'message': (r['comment'] as String?) ?? '',
        'date': '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}',
      };
    }).toList();
    setState(() => _loadingReviews = false);
  }

  @override
  void dispose() {
    _hotline.dispose();
    _email.dispose();
    super.dispose();
  }

  void _openSupport() => showDialog<void>(
    context: context,
    builder: (_) => SupportInfoDialog(
      hotline: _hotline,
      email: _email,
      onSave: _saveSupport,
    ),
  );

  Future<void> _saveSupport() async {
    await _service.saveSupportSettings(
      hotline: _hotline.text,
      email: _email.text,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Support details saved to Firebase.')),
    );
  }

  Map<String, dynamic> _toBusCardMap(BusModel b) {
    final reviews = _reviewsCache[b.id] ?? const <Map<String, String>>[];
    return {
      'name': b.name,
      'route': b.route,
      'rating': '4.8',
      'reviews': reviews,
    };
  }

  @override
  Widget build(BuildContext context) => GetBuilder<AdminController>(
    builder: (c) {
      final busMaps = c.buses.map(_toBusCardMap).toList();
      if (busMaps.isEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _pageHeader(),
            const SizedBox(height: 24),
            const Text('No buses found in Firebase yet.', style: TextStyle(color: AppColors.muted)),
          ],
        );
      }
      final safeIdx = _selectedBus.clamp(0, busMaps.length - 1);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _pageHeader(),
          const SizedBox(height: 24),
          if (_loadingReviews) const LinearProgressIndicator(minHeight: 2),
          LayoutBuilder(
            builder: (context, constraints) {
              final list = ReviewsBusList(
                buses: busMaps,
                selectedIndex: safeIdx,
                onSelect: (index) {
                  setState(() => _selectedBus = index);
                  _loadReviewsForCurrent();
                },
              );
              final panel = ReviewPanel(bus: busMaps[safeIdx]);
              if (constraints.maxWidth < 850) {
                return Column(children: [list, const SizedBox(height: 16), panel]);
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: list),
                  const SizedBox(width: 18),
                  Expanded(flex: 7, child: panel),
                ],
              );
            },
          ),
        ],
      );
    },
  );

  Widget _pageHeader() => LayoutBuilder(
    builder: (context, constraints) {
      final button = OutlinedButton.icon(
        onPressed: _openSupport,
        icon: const Icon(Icons.support_agent, size: 19, color: AppColors.amber),
        label: const Text('App Support Info'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          side: const BorderSide(color: AppColors.outlineVariant),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      );
      const text = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reviews by Bus & Support Control',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.text, letterSpacing: -0.2),
          ),
          SizedBox(height: 6),
          Text(
            'Select a bus to inspect its passenger reviews, or update 24/7 app support details.',
            style: TextStyle(fontSize: 14, color: AppColors.muted),
          ),
        ],
      );
      if (constraints.maxWidth < 680) {
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [text, const SizedBox(height: 14), button]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [Expanded(child: text), const SizedBox(width: 16), button],
      );
    },
  );
}
