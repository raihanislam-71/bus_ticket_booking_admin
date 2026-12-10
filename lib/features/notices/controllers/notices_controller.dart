import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/services/notice_firestore_service.dart';
import '../../admin/controllers/admin_controller.dart';
import '../models/notice_model.dart';

class NoticesController extends GetxController {
  final NoticeFirestoreService _service = NoticeFirestoreService();

  final List<NoticeModel> notices = [];
  bool isLoading = false;
  bool isSubmitting = false;
  StreamSubscription<List<NoticeModel>>? _sub;

  @override
  void onInit() {
    super.onInit();
    if (!Get.testMode &&
        Get.isRegistered<AdminController>() &&
        Get.find<AdminController>().isLoggedIn) {
      startSync();
    }
  }

  @override
  void onClose() {
    stopSync();
    super.onClose();
  }

  void startSync() {
    if (Get.testMode) return;
    _sub?.cancel();
    isLoading = true;
    update(['notices_list']);
    _sub = _service.watchNotices().listen(
      (items) {
        notices
          ..clear()
          ..addAll(items);
        isLoading = false;
        update(['notices_list']);
      },
      onError: (e) {
        debugPrint('Notices stream error: $e');
        isLoading = false;
        update(['notices_list']);
      },
    );
  }

  void stopSync() {
    _sub?.cancel();
    _sub = null;
    notices.clear();
  }

  Future<String?> publishNotice({
    required String title,
    required String message,
    required String type,
  }) async {
    final cleanTitle = title.trim();
    final cleanMessage = message.trim();
    if (cleanTitle.isEmpty) return 'Enter a notice title.';
    if (cleanMessage.isEmpty) return 'Enter a notice message.';

    final createdBy = Get.isRegistered<AdminController>()
        ? Get.find<AdminController>().currentAdminName
        : 'Admin';

    if (Get.testMode) {
      notices.insert(
        0,
        NoticeModel(
          id: 'notice_${DateTime.now().microsecondsSinceEpoch}',
          title: cleanTitle,
          message: cleanMessage,
          type: type,
          createdBy: createdBy,
          createdAt: DateTime.now(),
        ),
      );
      update(['notices_list']);
      return null;
    }

    isSubmitting = true;
    update(['notices_list']);
    try {
      await _service.createNotice(
        title: cleanTitle,
        message: cleanMessage,
        type: type,
        createdBy: createdBy,
      );
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      isSubmitting = false;
      update(['notices_list']);
    }
  }

  Future<void> toggleNotice(NoticeModel notice) async {
    final next = !notice.isActive;
    if (Get.testMode) {
      final idx = notices.indexWhere((n) => n.id == notice.id);
      if (idx != -1) notices[idx] = notice.copyWith(isActive: next);
      update(['notices_list']);
      return;
    }
    await _service.toggleNoticeStatus(notice.id, next);
  }

  Future<void> deleteNotice(NoticeModel notice) async {
    if (Get.testMode) {
      notices.removeWhere((n) => n.id == notice.id);
      update(['notices_list']);
      return;
    }
    await _service.deleteNotice(notice.id);
  }
}
