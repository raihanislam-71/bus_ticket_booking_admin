// ignore_for_file: deprecated_member_use
import 'dart:async';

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
  final Map<String, StreamSubscription<List<Map<String, dynamic>>>> _reviewSubs =
      {};

  @override
  void initState() {
    super.initState();
    _syncReviewStreams(Get.find<AdminController>().buses);
  }

  @override
  void dispose() {
    for (final sub in _reviewSubs.values) {
      sub.cancel();
    }
    _reviewSubs.clear();
    super.dispose();
  }

  void _syncReviewStreams(List<BusModel> buses) {
    if (Get.testMode) return;
    final activeIds = buses.map((b) => b.id).where((id) => id.isNotEmpty).toSet();
    final removed = _reviewSubs.keys.where((id) => !activeIds.contains(id)).toList();
    for (final id in removed) {
      _reviewSubs.remove(id)?.cancel();
      _reviewsCache.remove(id);
    }
    for (final busId in activeIds) {
      if (_reviewSubs.containsKey(busId)) continue;
      _reviewSubs[busId] = _service.watchBusReviews(busId).listen((raw) {
        _reviewsCache[busId] = _formatReviews(raw);
        if (mounted) setState(() {});
      });
    }
  }

  List<Map<String, String>> _formatReviews(List<Map<String, dynamic>> raw) {
    return raw.map((r) {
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
            (b) => b.id.isNotEmpty && !_reviewSubs.containsKey(b.id),
          )) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _syncReviewStreams(c.buses);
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
          LayoutBuilder(
            builder: (context, constraints) {
              final list = ReviewsBusList(
                buses: busMaps,
                selectedIndex: safeIdx,
                onSelect: (index) => setState(() => _selectedBus = index),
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
