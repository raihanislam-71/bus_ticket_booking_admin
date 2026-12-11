// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/services/admin_auth_service.dart';
import '../../../core/services/admin_config_firestore_service.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../support/controllers/support_controller.dart';
import '../../support/models/counter_support_model.dart';
import '../models/counter_admin_model.dart';

class CounterAdminsController extends GetxController {
  final AdminAuthService _authService = AdminAuthService();
  final AdminConfigFirestoreService _configService =
      AdminConfigFirestoreService();
  final List<CounterAdminModel> admins = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  void startSync() {
    _sub?.cancel();
    _sub = _authService.watchCounterAdmins().listen((snap) {
      admins
        ..clear()
        ..addAll(
          snap.docs
              .where((doc) => doc.data()['role'] == 'sub_admin')
              .map((doc) {
                final d = doc.data();
                return CounterAdminModel(
                  id: doc.id,
                  counterName: (d['counterName'] as String?) ?? 'Counter Admin',
                  email: (d['email'] as String?) ?? '',
                  password:
                      (d['password'] as String?)?.trim().isNotEmpty == true
                          ? d['password'] as String
                          : '••••••••',
                  phoneNumber: (d['phoneNumber'] as String?) ?? '',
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
    final next = !admin.isActive;
    admin.isActive = next;
    update();
    _syncSupportController(admin, active: next);
    if (Get.testMode) return;
    try {
      await _authService.updateCounterAdmin(admin.id, isActive: next);
      if (next) {
        await _configService.upsertCounterSupportCard(
          counterId: admin.id,
          counterName: admin.counterName,
          phoneNumber: admin.phoneNumber,
          email: admin.email,
        );
        AppSnackbar.success(
          'Counter Enabled',
          '${admin.counterName} can now sign in and appears in Support.',
        );
      } else {
        await _configService.deleteCounterSupportCard(admin.id);
        AppSnackbar.info(
          'Counter Paused',
          '${admin.counterName} login is paused and removed from Support.',
        );
      }
    } catch (e) {
      admin.isActive = !next;
      update();
      _syncSupportController(admin, active: !next);
      AppSnackbar.error('Error', 'Could not update counter status: $e');
    }
  }

  Future<void> deleteCounterAdmin(CounterAdminModel admin) async {
    final removedIndex = admins.indexWhere((item) => item.id == admin.id);
    if (removedIndex >= 0) {
      admins.removeAt(removedIndex);
      update();
    }
    _syncSupportController(admin, active: false);
    if (Get.testMode) return;
    try {
      await _authService.deleteCounterAdmin(admin.id);
      await _configService.deleteCounterSupportCard(admin.id);
      AppSnackbar.info(
        'Counter Admin Deleted',
        '${admin.counterName} has been removed from Firebase.',
      );
    } catch (e) {
      if (removedIndex >= 0) {
        admins.insert(removedIndex, admin);
        update();
      }
      _syncSupportController(admin, active: admin.isActive);
      rethrow;
    }
  }

  Future<void> addCounterAdmin({
    required String counterName,
    required String email,
    required String password,
    required String phoneNumber,
  }) async {
    if (Get.testMode) {
      final created = CounterAdminModel(
        id: 'ca_${DateTime.now().millisecondsSinceEpoch}',
        counterName: counterName.trim(),
        email: email.trim().toLowerCase(),
        password: password.trim(),
        phoneNumber: phoneNumber.trim(),
      );
      admins.insert(0, created);
      update();
      _syncSupportController(created, active: true);
      return;
    }
    try {
      final uid = await _authService.createCounterAdmin(
        counterName: counterName,
        email: email,
        password: password,
        phoneNumber: phoneNumber,
      );
      await _configService.upsertCounterSupportCard(
        counterId: uid,
        counterName: counterName,
        phoneNumber: phoneNumber,
        email: email,
      );
      AppSnackbar.success(
        'Counter Admin Created',
        '$counterName can now sign in.',
      );
    } on FormatException catch (e) {
      AppSnackbar.error('Error', e.message);
    } catch (e) {
      AppSnackbar.error('Error', e.toString());
    }
  }

  void _syncSupportController(
    CounterAdminModel admin, {
    required bool active,
  }) {
    if (!Get.isRegistered<SupportController>()) return;
    final support = Get.find<SupportController>();
    if (active) {
      support.upsertLocalCard(
        CounterSupportModel(
          counterId: admin.id,
          counterName: admin.counterName,
          supportName: '${admin.counterName} Support',
          phoneNumber: admin.phoneNumber,
          email: admin.email,
        ),
      );
    } else {
      support.removeLocalCard(admin.id);
    }
  }
}
