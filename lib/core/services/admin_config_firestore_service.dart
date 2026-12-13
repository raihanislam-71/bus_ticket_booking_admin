import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/firebase_endpoints.dart';

/// Firestore operations for coupons, reviews, payment settings, and support.
class AdminConfigFirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _couponsRef =>
      _db.collection(FirebaseEndpoints.collectionCoupons);
  CollectionReference<Map<String, dynamic>> get _busesRef =>
      _db.collection(FirebaseEndpoints.collectionBuses);
  CollectionReference<Map<String, dynamic>> get _paymentMethodsRef =>
      _db.collection(FirebaseEndpoints.collectionPaymentMethods);
  CollectionReference<Map<String, dynamic>> get _counterSupportRef =>
      _db.collection(FirebaseEndpoints.collectionCounterSupport);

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

  Future<void> updateCoupon(String docId, Map<String, dynamic> data) =>
      _couponsRef.doc(docId).update(data);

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
        .get();
    return _mapAndSortReviews(snap);
  }

  Stream<List<Map<String, dynamic>>> watchBusReviews(String busId) {
    if (busId.isEmpty) return Stream.value(const []);
    return _busesRef
        .doc(busId)
        .collection(FirebaseEndpoints.collectionReviews)
        .snapshots()
        .map(_mapAndSortReviews);
  }

  List<Map<String, dynamic>> _mapAndSortReviews(
    QuerySnapshot<Map<String, dynamic>> snap,
  ) {
    final items = snap.docs
        .map((doc) => {...doc.data(), 'docId': doc.id})
        .toList();
    items.sort((a, b) {
      final aTs = a['createdAt'];
      final bTs = b['createdAt'];
      final aMs = aTs is Timestamp ? aTs.millisecondsSinceEpoch : 0;
      final bMs = bTs is Timestamp ? bTs.millisecondsSinceEpoch : 0;
      return bMs.compareTo(aMs);
    });
    return items;
  }

  Future<Map<String, dynamic>?> fetchPaymentSettings() async {
    final doc = await _paymentMethodsRef
        .doc(FirebaseEndpoints.docPaymentConfig)
        .get();
    if (doc.exists && doc.data() != null) return doc.data();

    final legacyRef = _db.collection('settings').doc('payment_methods');
    final legacyDoc = await legacyRef.get();
    final legacyData = legacyDoc.data();
    if (legacyData != null) {
      await savePaymentSettings(legacyData);
      await legacyRef.delete();
      return legacyData;
    }
    return null;
  }

  Future<void> savePaymentSettings(Map<String, dynamic> data) =>
      _paymentMethodsRef.doc(FirebaseEndpoints.docPaymentConfig).set({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Stream<List<Map<String, dynamic>>> watchCounterSupportCards() =>
      _counterSupportRef.snapshots().map(
        (snap) => snap.docs
            .map((doc) => {...doc.data(), 'counterId': doc.id})
            .toList(),
      );

  Future<void> upsertCounterSupportCard({
    required String counterId,
    required String counterName,
    required String phoneNumber,
    required String email,
  }) => _counterSupportRef.doc(counterId).set({
    'counterId': counterId,
    'counterName': counterName.trim(),
    'supportName': '${counterName.trim()} Support',
    'phoneNumber': phoneNumber.trim(),
    'email': email.trim().toLowerCase(),
    'isActive': true,
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));

  Future<void> deleteCounterSupportCard(String counterId) =>
      _counterSupportRef.doc(counterId).delete();
}
