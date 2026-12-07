// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/services/admin_auth_service.dart';
import '../../../core/services/admin_firestore_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../analytics/controllers/analytics_controller.dart';
import '../../counter_admins/controllers/counter_admins_controller.dart';
import '../../coupons/controllers/coupons_controller.dart';
import '../../payments/controllers/payments_controller.dart';
import '../models/bus_model.dart';

class AdminController extends GetxController {
  final AdminAuthService _authService = AdminAuthService();
  final AdminFirestoreService _firestore = AdminFirestoreService();

  bool isDarkMode = true;
  bool isLoggedIn = false;
  bool isMainAdmin = true;
  bool isLoadingData = false;
  String currentAdminName = 'Raihan Islam';
  String currentAdminRole = 'Main Admin';
  String currentAdminInitials = 'MA';
  String page = 'analytics';
  String bookingFilter = 'All';
  String busModelFilter = 'All';
  String routeFilter = 'All Routes';
  String search = '';
  String selectedBus = '';
  String paymentMethod = 'Cash (Counter)';
  String travelDate = AdminFirestoreService.formatTravelDate(DateTime.now());
  final Set<int> selectedSeats = {};

  final List<BusModel> buses = [];
  final List<Map<String, String>> bookings = [];
  final List<Map<String, dynamic>> rawBookings = [];
  Map<String, Set<int>> _seatsByBusId = {};

  StreamSubscription<List<BusModel>>? _busesSub;
  StreamSubscription<Map<String, Set<int>>>? _seatsSub;
  StreamSubscription<List<Map<String, dynamic>>>? _bookingsSub;

  @override
  void onClose() {
    _cancelStreams();
    super.onClose();
  }

  void _startStreams() {
    _cancelStreams();
    isLoadingData = true;
    _busesSub = _firestore.watchBuses().listen((items) {
      buses..clear()..addAll(items);
      _applyBookedSeats();
      if (buses.isNotEmpty && !buses.any((b) => b.name == selectedBus)) {
        selectedBus = buses.first.name;
      }
      isLoadingData = false;
      _syncAnalytics();
      update();
    }, onError: (e) => debugPrint('Buses stream error: $e'));

    _seatsSub = _firestore.watchTripSeatsForDate(travelDate).listen((map) {
      _seatsByBusId = map;
      _applyBookedSeats();
      _syncAnalytics();
      update();
    }, onError: (e) => debugPrint('Trip seats stream error: $e'));

    _bookingsSub = _firestore.watchBookings().listen((docs) {
      rawBookings..clear()..addAll(docs);
      bookings..clear()..addAll(docs.map(AdminFirestoreService.mapBookingRow));
      _applyBookedSeats();
      _syncAnalytics();
      update();
    }, onError: (e) => debugPrint('Bookings stream error: $e'));

    if (Get.isRegistered<CouponsController>()) {
      Get.find<CouponsController>().startSync();
    }
    if (Get.isRegistered<PaymentsController>()) {
      Get.find<PaymentsController>().loadFromFirestore();
    }
    if (Get.isRegistered<CounterAdminsController>() && isMainAdmin) {
      Get.find<CounterAdminsController>().startSync();
    }
  }

  void _cancelStreams() {
    _busesSub?.cancel();
    _seatsSub?.cancel();
    _bookingsSub?.cancel();
  }

  void _applyBookedSeats() {
    for (final bus in buses) {
      final seats = Set<int>.from(_seatsByBusId[bus.id] ?? const <int>{});
      if (seats.isEmpty) {
        for (final b in rawBookings) {
          if ((b['status'] as String?)?.toLowerCase() == 'cancelled') continue;
          final bBusId = (b['busId'] as String?) ?? '';
          final bBusName = (b['busName'] as String?) ?? '';
          if ((bBusId.isNotEmpty && bBusId == bus.id) ||
              (bBusName.isNotEmpty && bBusName == bus.name)) {
            final rawSeats = b['seats'];
            if (rawSeats is List) {
              seats.addAll(rawSeats.whereType<num>().map((n) => n.toInt()));
            }
          }
        }
      }
      bus.bookedSeatNumbers..clear()..addAll(seats);
      bus.booked = seats.length;
    }
  }

  void _syncAnalytics() {
    if (Get.isRegistered<AnalyticsController>()) {
      Get.find<AnalyticsController>().recompute(buses: buses, bookings: rawBookings);
    }
  }

  void go(String next) {
    if (next == 'counter_admins' && !isMainAdmin) return;
    page = next;
    update();
  }

  Future<String?> signIn(String email, String password) async {
    if (Get.testMode) {
      final clean = email.trim().toLowerCase();
      if (Get.isRegistered<CounterAdminsController>()) {
        final match = Get.find<CounterAdminsController>().admins.where(
          (a) => a.email.toLowerCase() == clean && a.password == password && a.isActive,
        );
        if (match.isNotEmpty) {
          final isMain = match.first.id == 'test_main';
          isLoggedIn = true;
          isMainAdmin = isMain;
          currentAdminName = match.first.counterName;
          currentAdminRole = isMain ? 'Main Admin' : 'Sub Admin';
          currentAdminInitials = isMain ? 'MA' : 'SA';
          page = 'analytics';
          update();
          return null;
        }
      }
      return 'Invalid email or password.';
    }
    try {
      final result = await _authService.signIn(email, password);
      isLoggedIn = true;
      isMainAdmin = result.isMainAdmin;
      currentAdminName = result.name;
      currentAdminRole = result.role;
      currentAdminInitials = result.initials;
      page = 'analytics';
      _startStreams();
      update();
      return null;
    } on FormatException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> logout() async {
    _cancelStreams();
    if (!Get.testMode) {
      if (Get.isRegistered<CouponsController>()) Get.find<CouponsController>().stopSync();
      if (Get.isRegistered<CounterAdminsController>()) Get.find<CounterAdminsController>().stopSync();
      await _authService.signOut();
    }
    isLoggedIn = false;
    buses.clear();
    bookings.clear();
    rawBookings.clear();
    page = 'analytics';
    update();
  }

  void toggleTheme() {
    isDarkMode = !isDarkMode;
    Get.changeTheme(isDarkMode ? AppTheme.dark : AppTheme.light);
    update();
  }

  void filterBookings(String value) { bookingFilter = value; update(); }
  void filterBusModel(String value) { busModelFilter = value; update(); }
  void filterRoutes(String value) { routeFilter = value; update(); }
  void setSearch(String value) { search = value.toLowerCase(); update(); }

  void selectBus(BusModel bus) {
    selectedBus = bus.name;
    selectedSeats.clear();
    update();
  }

  Future<void> removeBus(BusModel bus) async {
    await _firestore.deleteBus(bus.id);
    if (selectedBus == bus.name) {
      selectedBus = buses.isEmpty ? '' : buses.first.name;
      selectedSeats.clear();
    }
    update();
  }

  void toggleSeat(int seat) {
    selectedSeats.contains(seat) ? selectedSeats.remove(seat) : selectedSeats.add(seat);
    update();
  }

  Future<void> toggleFleetSeat(BusModel bus, int seat) async {
    final nextSeats = Set<int>.from(bus.bookedSeatNumbers);
    nextSeats.contains(seat) ? nextSeats.remove(seat) : nextSeats.add(seat);
    await _firestore.setTripSeats(busId: bus.id, travelDate: travelDate, bookedSeats: nextSeats);
  }

  Future<void> addBus(
    String name, String route, int fare, int seats, {
    String coachClass = 'AC', List<String> features = const [],
    String boardingPoint = '', String dropoffPoint = '',
    String departure = '08:00 AM', String arrival = '', String duration = '', String distance = '',
    int? originalFare, int? discountAmount, int columns = 4, int lastRowSeats = 4,
    String imageUrl = '',
  }) async {
    final bus = BusModel(
      name: name, route: route, departure: departure, arrival: arrival,
      duration: duration, distance: distance, fare: fare, originalFare: originalFare,
      discountAmount: discountAmount, seats: seats, coachClass: coachClass,
      features: features, boardingPoint: boardingPoint, dropoffPoint: dropoffPoint,
      columns: columns, lastRowSeats: lastRowSeats, imageUrl: imageUrl,
    );
    if (Get.testMode) {
      buses.add(bus);
    } else {
      await _firestore.addBus(bus);
    }
    selectedBus = name;
    page = 'fleet';
    update();
  }

  Future<void> approve(Map<String, String> booking) async {
    final id = booking['id'] ?? '';
    if (id.isNotEmpty) await _firestore.updateBookingStatus(id, 'confirmed');
  }

  Future<void> toggleBookingStatus(Map<String, String> booking) async {
    final id = booking['id'] ?? '';
    if (id.isEmpty) return;
    await _firestore.updateBookingStatus(id, booking['status'] == 'Pending' ? 'confirmed' : 'pending');
  }

  Future<void> addBooking(String name, String phone, String method) async {
    if (buses.isEmpty || selectedSeats.isEmpty) return;
    final bus = buses.firstWhere((b) => b.name == selectedBus, orElse: () => buses.first);
    await _firestore.createPosBooking(
      bus: bus, travelDate: travelDate, seats: selectedSeats.toList()..sort(),
      passengerName: name, passengerPhone: phone, paymentMethod: method,
    );
    selectedSeats.clear();
    update();
  }
}
