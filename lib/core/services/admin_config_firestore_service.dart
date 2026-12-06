import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/firebase_endpoints.dart';

/// Firestore operations for coupons, reviews, payment settings, and support.
class AdminConfigFirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _couponsRef =>
      _db.collection(FirebaseEndpoints.collectionCoupons);
  CollectionReference<Map<String, dynamic>> get _busesRef =>
      _db.collection(FirebaseEndpoints.collectionBuses);
  CollectionReference<Map<String, dynamic>> get _settingsRef =>
      _db.collection(FirebaseEndpoints.collectionSettings);

  Stream<List<Map<String, dynamic>>> watchCoupons() => _couponsRef
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(
        (snap) => snap.docs
            .map((doc) => {...doc.data(), 'docId': doc.id})
            .toList(),
      );

  Future<void> saveCoupon(String docId, Map<String, dynamic> data) =>
      _couponsRef.doc(docId).set(data, SetOptions(merge: true));

  Future<void> updateCouponStatus(
    String docId, {
    required String status,
    required bool isActive,
  }) => _couponsRef.doc(docId).update({
    'status': status,
    'isActive': isActive,
    'updatedAt': FieldValue.serverTimestamp(),
  });

  Future<void> deleteCoupon(String docId) => _couponsRef.doc(docId).delete();

  Future<List<Map<String, dynamic>>> fetchBusReviews(String busId) async {
    if (busId.isEmpty) return const [];
    final snap = await _busesRef
        .doc(busId)
        .collection(FirebaseEndpoints.collectionReviews)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((doc) => {...doc.data(), 'docId': doc.id}).toList();
  }

  Future<Map<String, dynamic>?> fetchPaymentSettings() async {
    final doc = await _settingsRef
        .doc(FirebaseEndpoints.docPaymentMethods)
        .get();
    return doc.data();
  }

  Future<void> savePaymentSettings(Map<String, dynamic> data) => _settingsRef
      .doc(FirebaseEndpoints.docPaymentMethods)
      .set({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Future<Map<String, dynamic>?> fetchSupportSettings() async {
    final doc = await _settingsRef.doc(FirebaseEndpoints.docSupport).get();
    return doc.data();
  }

  Future<void> saveSupportSettings({
    required String hotline,
    required String email,
  }) => _settingsRef.doc(FirebaseEndpoints.docSupport).set({
    'hotline': hotline.trim(),
    'email': email.trim(),
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
}
