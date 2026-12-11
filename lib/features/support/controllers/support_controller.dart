// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/services/admin_config_firestore_service.dart';
import '../models/counter_support_model.dart';

class SupportController extends GetxController {
  final AdminConfigFirestoreService _service = AdminConfigFirestoreService();
  final List<CounterSupportModel> cards = [];
  StreamSubscription<List<Map<String, dynamic>>>? _sub;

  void startSync() {
    if (Get.testMode) return;
    _sub?.cancel();
    _sub = _service.watchCounterSupportCards().listen((rows) {
      cards
        ..clear()
        ..addAll(
          rows
              .where((row) => row['isActive'] != false)
              .map(CounterSupportModel.fromMap),
        )
        ..sort((a, b) => a.counterName.compareTo(b.counterName));
      update();
    }, onError: (e) => debugPrint('Counter support stream error: $e'));
  }

  void stopSync() {
    _sub?.cancel();
    cards.clear();
    update();
  }

  void upsertLocalCard(CounterSupportModel card) {
    final idx = cards.indexWhere((c) => c.counterId == card.counterId);
    if (idx >= 0) {
      cards[idx] = card;
    } else {
      cards.add(card);
    }
    cards.sort((a, b) => a.counterName.compareTo(b.counterName));
    update();
  }

  void removeLocalCard(String counterId) {
    cards.removeWhere((c) => c.counterId == counterId);
    update();
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
