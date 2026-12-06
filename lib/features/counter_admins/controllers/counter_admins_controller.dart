// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/services/admin_auth_service.dart';
import '../models/counter_admin_model.dart';

class CounterAdminsController extends GetxController {
  final AdminAuthService _authService = AdminAuthService();
  final List<CounterAdminModel> admins = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  void startSync() {
    _sub?.cancel();
    _sub = _authService.watchCounterAdmins().listen((snap) {
      admins
        ..clear()
        ..addAll(
          snap.docs.map((doc) {
            final d = doc.data();
            return CounterAdminModel(
              id: doc.id,
              counterName: (d['counterName'] as String?) ?? 'Counter Admin',
              email: (d['email'] as String?) ?? '',
              password: '••••••••',
              isActive: (d['isActive'] as bool?) ?? true,
            );
          }),
        );
      update();
    }, onError: (e) => debugPrint('Counter admins stream error: $e'));
  }

  void stopSync() {
    _sub?.cancel();
    admins.clear();
    update();
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }

  Future<void> toggleActive(CounterAdminModel admin) async {
    await _authService.updateCounterAdmin(admin.id, isActive: !admin.isActive);
  }

  Future<void> saveCredentials(
    CounterAdminModel admin, {
    required String counterName,
    required String email,
    required String password,
  }) async {
    await _authService.updateCounterAdmin(
      admin.id,
      counterName: counterName.trim().isNotEmpty ? counterName.trim() : null,
    );
  }

  Future<void> addCounterAdmin({
    required String counterName,
    required String email,
    required String password,
  }) async {
    if (Get.testMode) {
      admins.insert(
        0,
        CounterAdminModel(
          id: 'ca_${DateTime.now().millisecondsSinceEpoch}',
          counterName: counterName.trim(),
          email: email.trim().toLowerCase(),
          password: password.trim(),
        ),
      );
      update();
      return;
    }
    try {
      await _authService.createCounterAdmin(
        counterName: counterName,
        email: email,
        password: password,
      );
      Get.snackbar('Counter Admin Created', '$counterName can now sign in.');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }
}
