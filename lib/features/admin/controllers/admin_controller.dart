// ignore_for_file: deprecated_member_use
import 'package:get/get.dart';

import '../models/bus_model.dart';

class AdminController extends GetxController {
  String page = 'analytics';
  String bookingFilter = 'All';
  String busModelFilter = 'All';
  String routeFilter = 'All Routes';
  String search = '';
  String selectedBus = 'Rai Bus Premier AC';
  String paymentMethod = 'Cash (Counter)';
  final Set<int> selectedSeats = {};
  final List<BusModel> buses = [
    BusModel(
      name: 'Rai Bus Premier AC',
      route: 'Dhaka \u2192 Chittagong',
      distance: '410 km',
      departure: '08:00 AM',
      arrival: '02:30 PM',
      fare: 750,
      originalFare: 900,
      seats: 32,
      booked: 5,
      coachClass: 'AC',
      columns: 4,
      lastRowSeats: 4,
      bookedSeatNumbers: {6, 12, 18, 24, 30},
    ),
    BusModel(
      name: 'Rai Bus Royal AC',
      route: "Dhaka \u2192 Cox's Bazar",
      distance: '390 km',
      departure: '09:30 PM',
      arrival: '06:00 AM',
      fare: 950,
      originalFare: 1150,
      seats: 33,
      booked: 9,
      coachClass: 'AC Sleeper',
      columns: 3,
      lastRowSeats: 3,
      bookedSeatNumbers: {2, 5, 8, 11, 14, 19, 22, 27, 31},
    ),
    BusModel(
      name: 'Rai Bus Executive AC',
      route: 'Dhaka \u2192 Sylhet',
      distance: '245 km',
      departure: '10:00 AM',
      arrival: '04:00 PM',
      fare: 850,
      originalFare: 1000,
      seats: 32,
      booked: 10,
      coachClass: 'AC',
      columns: 4,
      lastRowSeats: 4,
      bookedSeatNumbers: {1, 3, 4, 7, 10, 15, 20, 25, 28, 32},
    ),
  ];
  final List<Map<String, String>> bookings = [
    {
      'id': 'RB1796240336058000',
      'bus': 'Rai Bus Premier AC',
      'name': 'Raihan Islam',
      'phone': '01721693176',
      'seat': '1',
      'route': 'Dhaka \u2192 Chittagong',
      'fare': '\u09F3750',
      'method': 'bKash',
      'status': 'Confirmed',
    },
    {
      'id': 'RB1796240336058019',
      'bus': 'Rai Bus Premier AC',
      'name': 'Sadia Rahman',
      'phone': '01711902233',
      'seat': '6',
      'route': 'Dhaka \u2192 Chittagong',
      'fare': '\u09F3750',
      'method': 'bKash',
      'status': 'Pending',
    },
    {
      'id': 'RB1796240336058089',
      'bus': 'Rai Bus Royal AC',
      'name': 'Tanvir Ahmed',
      'phone': '01819442100',
      'seat': '14',
      'route': "Dhaka \u2192 Cox's Bazar",
      'fare': '\u09F3950',
      'method': 'Card Payment',
      'status': 'Pending',
    },
    {
      'id': 'RB1796240336058114',
      'bus': 'Rai Bus Royal AC',
      'name': 'Farhana Karim',
      'phone': '01911223344',
      'seat': '8',
      'route': "Dhaka \u2192 Cox's Bazar",
      'fare': '\u09F3950',
      'method': 'Rocket',
      'status': 'Confirmed',
    },
    {
      'id': 'RB1796240336058042',
      'bus': 'Rai Bus Sleeper',
      'name': 'Nusrat Jahan',
      'phone': '01755889911',
      'seat': '4',
      'route': 'Dhaka \u2192 Chittagong',
      'fare': '\u09F31,250',
      'method': 'Nagad',
      'status': 'Confirmed',
    },
    {
      'id': 'RB1796240336058155',
      'bus': 'Rai Bus Sleeper',
      'name': 'Mehedi Hasan',
      'phone': '01612334455',
      'seat': '5',
      'route': 'Dhaka \u2192 Chittagong',
      'fare': '\u09F31,250',
      'method': 'bKash',
      'status': 'Confirmed',
    },
  ];

  void go(String next) {
    page = next;
    update();
  }

  void filterBookings(String value) {
    bookingFilter = value;
    update();
  }

  void filterBusModel(String value) {
    busModelFilter = value;
    update();
  }

  void filterRoutes(String value) {
    routeFilter = value;
    update();
  }

  void setSearch(String value) {
    search = value.toLowerCase();
    update();
  }

  void selectBus(BusModel bus) {
    selectedBus = bus.name;
    selectedSeats.clear();
    update();
  }

  void removeBus(BusModel bus) {
    buses.remove(bus);
    if (selectedBus == bus.name) {
      selectedBus = buses.isEmpty ? '' : buses.first.name;
      selectedSeats.clear();
    }
    update();
  }

  void toggleSeat(int seat) {
    selectedSeats.contains(seat)
        ? selectedSeats.remove(seat)
        : selectedSeats.add(seat);
    update();
  }

  void toggleFleetSeat(BusModel bus, int seat) {
    if (bus.bookedSeatNumbers.contains(seat)) {
      bus.bookedSeatNumbers.remove(seat);
    } else {
      bus.bookedSeatNumbers.add(seat);
    }
    bus.booked = bus.bookedSeatNumbers.length;
    update();
  }

  void addBus(
    String name,
    String route,
    int fare,
    int seats, {
    String coachClass = 'AC',
    List<String> features = const [],
    String boardingPoint = '',
    String dropoffPoint = '',
    String departure = '08:00 AM',
    String arrival = '',
    String distance = '',
    int? originalFare,
    int? discountAmount,
    int columns = 4,
    int lastRowSeats = 4,
  }) {
    buses.add(
      BusModel(
        name: name,
        route: route,
        departure: departure,
        arrival: arrival,
        distance: distance,
        fare: fare,
        originalFare: originalFare,
        discountAmount: discountAmount,
        seats: seats,
        coachClass: coachClass,
        features: features,
        boardingPoint: boardingPoint,
        dropoffPoint: dropoffPoint,
        columns: columns,
        lastRowSeats: lastRowSeats,
      ),
    );
    selectedBus = name;
    page = 'fleet';
    update();
  }

  void approve(Map<String, String> booking) {
    booking['status'] = 'Confirmed';
    update();
  }

  void toggleBookingStatus(Map<String, String> booking) {
    booking['status'] = booking['status'] == 'Pending'
        ? 'Confirmed'
        : 'Pending';
    update();
  }

  void addBooking(String name, String phone, String method) {
    final bus = buses.firstWhere((b) => b.name == selectedBus);
    bookings.insert(0, {
      'id': 'RB${DateTime.now().millisecondsSinceEpoch}',
      'bus': bus.name,
      'name': name,
      'phone': phone,
      'seat': selectedSeats.join(', '),
      'route': bus.route,
      'fare': '\u09F3${bus.fare * selectedSeats.length}',
      'method': method,
      'status': 'Confirmed',
    });
    bus.bookedSeatNumbers.addAll(selectedSeats);
    bus.booked = bus.bookedSeatNumbers.length;
    selectedSeats.clear();
    update();
  }
}
