// ignore_for_file: deprecated_member_use
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/admin_config_firestore_service.dart';
import '../../admin/controllers/admin_controller.dart';
import '../../admin/models/bus_model.dart';
import 'reviews_bus_list.dart';
import 'reviews_header.dart';
import 'reviews_rating.dart';
import 'reviews_widgets.dart';

class ReviewsView extends StatefulWidget {
  const ReviewsView({super.key});
  @override
  State<ReviewsView> createState() => _ReviewsViewState();
}

class _ReviewsViewState extends State<ReviewsView> {
  final _service = AdminConfigFirestoreService();
  int _selectedBus = 0;
  final Map<String, List<Map<String, String>>> _reviewsCache = {};
  final Set<String> _loadedBusIds = {};
  bool _loadingReviews = false;

  @override
  void initState() {
    super.initState();
    _loadAllBusReviews(Get.find<AdminController>().buses);
  }

  Future<void> _loadAllBusReviews(
    List<BusModel> buses, {
    bool force = false,
  }) async {
    if (Get.testMode) return;
    final targets = buses
        .where(
          (b) => b.id.isNotEmpty && (force || !_loadedBusIds.contains(b.id)),
        )
        .toList();
    if (targets.isEmpty) return;

    for (final b in targets) {
      _loadedBusIds.add(b.id);
    }
    if (mounted) setState(() => _loadingReviews = true);

    await Future.wait(targets.map(_fetchAndCacheBusReviews));
    if (mounted) setState(() => _loadingReviews = false);
  }

  Future<void> _fetchAndCacheBusReviews(BusModel bus) async {
    try {
      final raw = await _service.fetchBusReviews(bus.id);
      _reviewsCache[bus.id] = raw.map((r) {
        final ts = r['createdAt'];
        final dt = ts is Timestamp ? ts.toDate() : null;
        final rating = reviewRatingValue(r['rating']).toStringAsFixed(1);
        final name =
            (r['passengerName'] as String?) ??
            (r['userName'] as String?) ??
            (r['name'] as String?) ??
            '';
        final message =
            (r['comment'] as String?) ??
            (r['review'] as String?) ??
            (r['message'] as String?) ??
            '';
        return {
          'name': name,
          'rating': rating,
          'message': message,
          'date': dt == null
              ? ''
              : '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}',
        };
      }).toList();
    } catch (_) {
      _reviewsCache.putIfAbsent(bus.id, () => const []);
    }
  }

  Map<String, dynamic> _toBusCardMap(BusModel b) {
    final reviews = _reviewsCache[b.id] ?? const <Map<String, String>>[];
    final avg = averageReviewRating(reviews);
    return {
      'name': b.name,
      'route': b.route,
      'coachClass': b.coachClass,
      'schedule': b.scheduleLabel,
      'rating': avg == 0 ? '0' : avg.toStringAsFixed(1),
      'reviews': reviews,
    };
  }

  @override
  Widget build(BuildContext context) => GetBuilder<AdminController>(
    builder: (c) {
      if (!Get.testMode &&
          c.buses.any(
            (b) => b.id.isNotEmpty && !_loadedBusIds.contains(b.id),
          )) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _loadAllBusReviews(c.buses);
        });
      }
      final busMaps = c.buses.map(_toBusCardMap).toList();
      if (busMaps.isEmpty) {
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReviewsHeader(),
            SizedBox(height: 24),
            Text(
              'No buses found in Firebase yet.',
              style: TextStyle(color: AppColors.muted),
            ),
          ],
        );
      }
      final safeIdx = _selectedBus.clamp(0, busMaps.length - 1);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ReviewsHeader(),
          const SizedBox(height: 20),
          if (_loadingReviews) const LinearProgressIndicator(minHeight: 2),
          LayoutBuilder(
            builder: (context, constraints) {
              final list = ReviewsBusList(
                buses: busMaps,
                selectedIndex: safeIdx,
                onSelect: (index) {
                  setState(() => _selectedBus = index);
                  _loadAllBusReviews([c.buses[index]], force: true);
                },
              );
              final panel = ReviewPanel(bus: busMaps[safeIdx]);
              if (constraints.maxWidth < 850) {
                return Column(
                  children: [list, const SizedBox(height: 16), panel],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: list),
                  const SizedBox(width: 14),
                  Expanded(flex: 7, child: panel),
                ],
              );
            },
          ),
        ],
      );
    },
  );
}
