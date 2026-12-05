// ignore_for_file: deprecated_member_use
class BusModel {
  BusModel({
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
    this.originalFare,
    this.discountAmount,
    this.columns = 4,
    this.lastRowSeats = 4,
    Set<int>? bookedSeatNumbers,
  }) : bookedSeatNumbers =
           bookedSeatNumbers ??
           {for (int i = 1; i <= booked && i <= seats; i++) i};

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
  final int? originalFare;
  final int? discountAmount;
  final int columns;
  final int lastRowSeats;
  final Set<int> bookedSeatNumbers;

  int get effectiveColumns => columns == 3 ? 3 : 4;

  int get effectiveLastRowSeats => effectiveColumns == 3
      ? lastRowSeats.clamp(3, 4)
      : lastRowSeats.clamp(4, 5);
}
