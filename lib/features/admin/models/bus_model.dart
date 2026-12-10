// ignore_for_file: deprecated_member_use
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/utils/bus_schedule_helper.dart';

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
    this.scheduleIntervalDays = 1,
    this.scheduleStartDate = '',
    this.advanceBookingDays = 15,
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
  final int scheduleIntervalDays;
  final String scheduleStartDate;
  final int advanceBookingDays;
  final Set<int> bookedSeatNumbers;

  String get scheduleLabel =>
      scheduleIntervalDays <= 1 ? 'Daily' : 'Every $scheduleIntervalDays days';

  ({String travelDate, DateTime departureAt})? nextDeparture([DateTime? now]) =>
      BusScheduleHelper.nextDeparture(
        intervalDays: scheduleIntervalDays,
        startDateRaw: scheduleStartDate,
        departureTime: departure,
        now: now,
      );

  static int compareByNextDeparture(BusModel a, BusModel b, [DateTime? now]) {
    final currentNow = now ?? DateTime.now();
    final aDep = a.nextDeparture(currentNow)?.departureAt;
    final bDep = b.nextDeparture(currentNow)?.departureAt;
    if (aDep != null && bDep != null) return aDep.compareTo(bDep);
    if (aDep != null) return -1;
    if (bDep != null) return 1;
    final aMin = BusScheduleHelper.parseTimeMinutes(a.departure) ?? 1440;
    final bMin = BusScheduleHelper.parseTimeMinutes(b.departure) ?? 1440;
    return aMin.compareTo(bMin);
  }

  String activeTripDate([DateTime? now]) =>
      nextDeparture(now)?.travelDate ??
      BusScheduleHelper.formatStorageDate(now ?? DateTime.now());

  bool canIssueCounterTicket([DateTime? now]) =>
      BusScheduleHelper.canIssueCounterTicket(
        intervalDays: scheduleIntervalDays,
        startDateRaw: scheduleStartDate,
        departureTime: departure,
        now: now,
      );

  String nextTripLabel([DateTime? now]) {
    final next = nextDeparture(now);
    if (next == null) return 'No upcoming departure scheduled';
    final dateText = BusScheduleHelper.formatDisplayDate(next.departureAt);
    final timeText = departure.isNotEmpty ? departure : 'Scheduled';
    return 'Next Trip: $dateText \u00B7 $timeText';
  }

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
      scheduleIntervalDays: (((data['scheduleIntervalDays'] ??
                  data['intervalDays'] ??
                  data['frequencyDays']) as num?)
              ?.toInt() ??
          1)
          .clamp(1, 15),
      scheduleStartDate: _parseStartDate(
        data['scheduleStartDate'] ?? data['startDate'],
      ),
      advanceBookingDays: (((data['advanceBookingDays'] ??
                  data['preBookDays']) as num?)
              ?.toInt() ??
          15)
          .clamp(1, 15),
      bookedSeatNumbers: seatSet,
    );
  }

  static String _parseStartDate(dynamic raw) {
    if (raw is Timestamp) {
      final d = raw.toDate();
      final y = d.year.toString().padLeft(4, '0');
      final m = d.month.toString().padLeft(2, '0');
      final day = d.day.toString().padLeft(2, '0');
      return '$y-$m-$day';
    }
    if (raw is String) return raw.trim();
    return '';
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
    'scheduleIntervalDays': scheduleIntervalDays,
    if (scheduleStartDate.isNotEmpty) 'scheduleStartDate': scheduleStartDate,
    'advanceBookingDays': advanceBookingDays,
    if (imageUrl.isNotEmpty || !isNew) 'imageUrl': imageUrl,
    if (isNew) 'rating': 4.8,
    if (isNew) 'reviewsCount': 0,
    if (isNew) 'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
