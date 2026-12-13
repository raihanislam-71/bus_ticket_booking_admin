import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../features/admin/models/bus_model.dart';
import '../constants/firebase_endpoints.dart';

/// Centralized Firestore operations for buses, trip seats, and bookings.
class AdminFirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _busesRef =>
      _db.collection(FirebaseEndpoints.collectionBuses);
  CollectionReference<Map<String, dynamic>> get _tripSeatsRef =>
      _db.collection(FirebaseEndpoints.collectionTripSeats);
  CollectionReference<Map<String, dynamic>> get _bookingsRef =>
      _db.collection(FirebaseEndpoints.collectionBookings);

  static String formatTravelDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static Map<String, String> mapBookingRow(Map<String, dynamic> d) {
    final rawStatus = ((d['status'] as String?) ?? 'confirmed').toLowerCase();
    final status = switch (rawStatus) {
      'pending' => 'Pending',
      'cancelled' => 'Cancelled',
      _ => 'Confirmed',
    };
    final seatsList = d['seats'] is List
        ? (d['seats'] as List).join(', ')
        : '${d['seat'] ?? ''}';
    final amount = (d['totalAmount'] as num?)?.toInt() ?? 0;
    final currency = (d['currency'] as String?) ?? '৳';
    final seatCount = d['seats'] is List
        ? (d['seats'] as List).where((seat) => '$seat'.isNotEmpty).length
        : 1;
    final farePerSeat =
        (d['farePerSeat'] as num?)?.toInt() ??
        (d['seatFare'] as num?)?.toInt() ??
        (seatCount > 0 ? (amount / seatCount).round() : amount);
    return {
      'id': (d['bookingId'] as String?) ?? (d['docId'] as String?) ?? '',
      'busId': (d['busId'] as String?) ?? '',
      'bus': (d['busName'] as String?) ?? '',
      'name': (d['passengerName'] as String?) ?? '',
      'phone': (d['passengerPhone'] as String?) ?? '',
      'seat': seatsList,
      'route': (d['route'] as String?) ?? '',
      'travelDate': (d['travelDate'] as String?) ?? '',
      'departureTime':
          (d['departureTime'] as String?) ?? (d['departs'] as String?) ?? '',
      'coachClass':
          (d['coachClass'] as String?) ?? (d['category'] as String?) ?? 'AC',
      'fare': '$currency$amount',
      'farePerSeat': '$currency$farePerSeat',
      'method': (d['paymentMethod'] as String?) ?? 'Cash',
      'status': status,
    };
  }

  Stream<List<BusModel>> watchBuses() => _busesRef.snapshots().map(
    (snap) => snap.docs
        .map((doc) => BusModel.fromFirestore(doc.id, doc.data()))
        .toList(),
  );

  Future<String> addBus(BusModel bus) async {
    final ref = await _busesRef.add(bus.toFirestore(isNew: true));
    return ref.id;
  }

  Future<void> updateBus(BusModel bus) async {
    if (bus.id.isEmpty) return;
    await _busesRef.doc(bus.id).update(bus.toFirestore());
  }

  Future<void> deleteBus(String busId) async {
    if (busId.isEmpty) return;
    await _busesRef.doc(busId).delete();
  }

  Stream<Map<String, Set<int>>> watchTripSeatsForDate(String travelDate) =>
      _tripSeatsRef.where('travelDate', isEqualTo: travelDate).snapshots().map((
        snap,
      ) {
        final result = <String, Set<int>>{};
        for (final doc in snap.docs) {
          final data = doc.data();
          final busId = (data['busId'] as String?) ?? '';
          final raw = data['bookedSeats'];
          if (busId.isNotEmpty && raw is List) {
            result[busId] = raw.whereType<num>().map((n) => n.toInt()).toSet();
          }
        }
        return result;
      });

  /// Watches `trip_seats` from [fromDate] onward, keyed by `${busId}_$travelDate`.
  Stream<Map<String, Set<int>>> watchUpcomingTripSeats(String fromDate) =>
      _tripSeatsRef
          .where('travelDate', isGreaterThanOrEqualTo: fromDate)
          .snapshots()
          .map((snap) {
            final result = <String, Set<int>>{};
            for (final doc in snap.docs) {
              final data = doc.data();
              final busId = (data['busId'] as String?) ?? '';
              final date = (data['travelDate'] as String?) ?? '';
              final raw = data['bookedSeats'];
              if (busId.isNotEmpty && date.isNotEmpty && raw is List) {
                result['${busId}_$date'] = raw
                    .whereType<num>()
                    .map((n) => n.toInt())
                    .toSet();
              }
            }
            return result;
          });

  Future<void> setTripSeats({
    required String busId,
    required String travelDate,
    required Set<int> bookedSeats,
  }) async {
    final sorted = bookedSeats.toList()..sort();
    await _tripSeatsRef.doc('${busId}_$travelDate').set({
      'busId': busId,
      'travelDate': travelDate,
      'bookedSeats': sorted,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<Map<String, dynamic>>> watchBookings() =>
      _bookingsRef.snapshots().map((snap) {
        final docs = snap.docs.map((doc) {
          final data = doc.data();
          return {...data, 'docId': doc.id};
        }).toList();
        docs.sort(
          (a, b) => _bookingSortMillis(b).compareTo(_bookingSortMillis(a)),
        );
        return docs;
      });

  static int _bookingSortMillis(Map<String, dynamic> d) {
    final ts = d['createdAt'] ?? d['bookedAt'] ?? d['updatedAt'];
    if (ts is Timestamp) return ts.millisecondsSinceEpoch;
    if (ts is DateTime) return ts.millisecondsSinceEpoch;
    if (ts is int) return ts;
    if (ts is String) {
      final dt = DateTime.tryParse(ts);
      if (dt != null) return dt.millisecondsSinceEpoch;
    }
    final rawTravel = (d['travelDate'] as String?) ?? '';
    final travelDt = DateTime.tryParse(rawTravel.trim());
    return travelDt?.millisecondsSinceEpoch ?? 0;
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    await _bookingsRef.doc(bookingId).update({
      'status': status.toLowerCase(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Atomically reserves seats in `trip_seats` and creates a counter booking.
  Future<String> createPosBooking({
    required BusModel bus,
    required String travelDate,
    required List<int> seats,
    required String passengerName,
    required String passengerPhone,
    required String paymentMethod,
  }) async {
    final bookingId = 'RB${DateTime.now().microsecondsSinceEpoch}';
    final uid = _auth.currentUser?.uid ?? 'admin_pos';
    final seatDocRef = _tripSeatsRef.doc('${bus.id}_$travelDate');
    final bookingDocRef = _bookingsRef.doc(bookingId);
    final totalAmount = bus.fare * seats.length;

    await _db.runTransaction((tx) async {
      final seatSnap = await tx.get(seatDocRef);
      final existing = <int>{};
      final rawSeats = seatSnap.data()?['bookedSeats'];
      if (rawSeats is List) {
        existing.addAll(rawSeats.whereType<num>().map((n) => n.toInt()));
      }
      final conflicts = seats.where(existing.contains).toList();
      if (conflicts.isNotEmpty) {
        throw StateError('Seat(s) ${conflicts.join(', ')} already booked.');
      }
      final updatedSeats = {...existing, ...seats}.toList()..sort();
      tx.set(seatDocRef, {
        'busId': bus.id,
        'travelDate': travelDate,
        'bookedSeats': updatedSeats,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      tx.set(bookingDocRef, {
        'bookingId': bookingId,
        'userId': uid,
        'busId': bus.id,
        'busName': bus.name,
        'route': bus.route,
        'travelDate': travelDate,
        'departureTime': bus.departure,
        'arrivalTime': bus.arrival.isNotEmpty ? bus.arrival : bus.departure,
        'seats': seats,
        'passengerName': passengerName.trim(),
        'passengerPhone': passengerPhone.trim(),
        'passengerEmail': '',
        'totalAmount': totalAmount,
        'discountAmount': 0,
        'couponCode': null,
        'currency': '৳',
        'paymentMethod': paymentMethod,
        'status': 'confirmed',
        'source': 'counter_pos',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });

    return bookingId;
  }
}
