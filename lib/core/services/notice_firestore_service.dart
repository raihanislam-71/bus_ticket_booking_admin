import 'package:cloud_firestore/cloud_firestore.dart';

import '../../features/notices/models/notice_model.dart';
import '../constants/firebase_endpoints.dart';

/// Handles Firestore CRUD operations for admin notices in `notifications`.
class NoticeFirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _noticesRef =>
      _db.collection(FirebaseEndpoints.collectionNotifications);

  Stream<List<NoticeModel>> watchNotices() => _noticesRef
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(
        (snap) => snap.docs
            .map((doc) => NoticeModel.fromFirestore(doc.id, doc.data()))
            .toList(),
      );

  Future<String> createNotice({
    required String title,
    required String message,
    required String type,
    required String createdBy,
  }) async {
    final docRef = _noticesRef.doc();
    await docRef.set({
      'id': docRef.id,
      'title': title.trim(),
      'message': message.trim(),
      'type': type,
      'audience': 'all_users',
      'isActive': true,
      'pushRequested': true,
      'pushSent': false,
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  Future<void> toggleNoticeStatus(String id, bool isActive) =>
      _noticesRef.doc(id).update({
        'isActive': isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Future<void> deleteNotice(String id) => _noticesRef.doc(id).delete();
}
