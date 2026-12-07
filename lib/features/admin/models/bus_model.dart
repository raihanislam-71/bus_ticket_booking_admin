// ignore_for_file: deprecated_member_use
import 'package:cloud_firestore/cloud_firestore.dart';

class BusModel {
  BusModel({
    this.id = '',
    required this.name,
    required this.route,
    required this.departure,
    required this.fare,
    required this.seats,
    this.booked = 0,
    this.coachClass = 'AC',
    this.features = const [],
    this.boardingPoint = '',
    this.dropoffPoint = '',
    this.distance = '',
    this.arrival = '',
    this.duration = '',
    this.originalFare,
    this.discountAmount,
    this.columns = 4,
    this.lastRowSeats = 4,
    this.isActive = true,
    this.imageUrl = '',
    Set<int>? bookedSeatNumbers,
  }) : bookedSeatNumbers =
           bookedSeatNumbers ??
           {for (int i = 1; i <= booked && i <= seats; i++) i};

  final String id;
  final String name;
  final String route;
  final String departure;
  final int fare;
  final int seats;
  int booked;
  final String coachClass;
  final List<String> features;
  final String boardingPoint;
  final String dropoffPoint;
  final String distance;
  final String arrival;
  final String duration;
  final int? originalFare;
  final int? discountAmount;
  final int columns;
  final int lastRowSeats;
  final bool isActive;
  final String imageUrl;
  final Set<int> bookedSeatNumbers;

  int get effectiveColumns => columns == 3 ? 3 : 4;

  int get effectiveLastRowSeats => effectiveColumns == 3
      ? lastRowSeats.clamp(3, 4)
      : lastRowSeats.clamp(4, 5);

  factory BusModel.fromFirestore(
    String id,
    Map<String, dynamic> data, {
    Set<int>? bookedSeats,
  }) {
    final seatSet = bookedSeats ?? <int>{};
    final rawFeatures = data['features'];
    return BusModel(
      id: id,
      name: (data['name'] as String?) ?? '',
      route: (data['route'] as String?) ?? '',
      departure:
          (data['departs'] as String?) ?? (data['departure'] as String?) ?? '',
      arrival:
          (data['arrives'] as String?) ?? (data['arrival'] as String?) ?? '',
      duration: (data['duration'] as String?) ?? '',
      distance: (data['distance'] as String?) ?? '',
      fare: ((data['price'] ?? data['fare']) as num?)?.toInt() ?? 0,
      originalFare: ((data['oldPrice'] ?? data['originalFare']) as num?)
          ?.toInt(),
      discountAmount: (data['discountAmount'] as num?)?.toInt(),
      seats: ((data['totalSeats'] ?? data['seats']) as num?)?.toInt() ?? 32,
      booked: seatSet.length,
      coachClass:
          (data['category'] as String?) ??
          (data['coachClass'] as String?) ??
          'AC',
      features: rawFeatures is List
          ? rawFeatures.map((e) => '$e').toList()
          : const [],
      boardingPoint: (data['boardingPoint'] as String?) ?? '',
      dropoffPoint:
          (data['dropOffPoint'] as String?) ??
          (data['dropoffPoint'] as String?) ??
          '',
      columns: (data['columns'] as num?)?.toInt() ?? 4,
      lastRowSeats: (data['lastRowSeats'] as num?)?.toInt() ?? 4,
      isActive: (data['isActive'] as bool?) ?? true,
      imageUrl: (data['imageUrl'] as String?) ?? '',
      bookedSeatNumbers: seatSet,
    );
  }

  /// Serializes to Firestore using canonical fields expected by the User App.
  Map<String, dynamic> toFirestore({bool isNew = false}) => {
    'name': name,
    'route': route,
    'departs': departure,
    'arrives': arrival,
    'duration': duration.isNotEmpty ? duration : '6h 00m',
    'distance': distance,
    'price': fare,
    'oldPrice': originalFare,
    'discountAmount': discountAmount,
    'currency': '৳',
    'totalSeats': seats,
    'category': coachClass,
    'features': features,
    'boardingPoint': boardingPoint,
    'dropOffPoint': dropoffPoint,
    'columns': effectiveColumns,
    'lastRowSeats': effectiveLastRowSeats,
    'isActive': isActive,
    if (imageUrl.isNotEmpty) 'imageUrl': imageUrl,
    if (isNew) 'rating': 4.8,
    if (isNew) 'reviewsCount': 0,
    if (isNew) 'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
