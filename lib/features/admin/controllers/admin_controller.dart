// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/services/admin_auth_service.dart';
import '../../../core/services/admin_firestore_service.dart';
import '../../../core/services/session_storage_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/bus_schedule_helper.dart';
import '../../../core/widgets/admin_widgets.dart';
import '../../analytics/controllers/analytics_controller.dart';
import '../../counter_admins/controllers/counter_admins_controller.dart';
import '../../coupons/controllers/coupons_controller.dart';
import '../../notices/controllers/notices_controller.dart';
import '../../payments/controllers/payments_controller.dart';
import '../../support/controllers/support_controller.dart';
import '../models/bus_model.dart';

class AdminController extends GetxController {
  AdminController({SessionStorageService? sessionStorage})
    : _sessionStorage = sessionStorage ?? SessionStorageService();

  final AdminAuthService _authService = AdminAuthService();
  final AdminFirestoreService _firestore = AdminFirestoreService();
  final SessionStorageService _sessionStorage;

  bool isDarkMode = true;
  bool isLoggedIn = false;
  bool isRestoringSession = false;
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
  String selectedBusId = '';
  String paymentMethod = 'Cash (Counter)';
  String travelDate = AdminFirestoreService.formatTravelDate(DateTime.now());
  BusModel? editingBus;
  final Set<int> selectedSeats = {};

  final List<BusModel> buses = [];
  final List<Map<String, String>> bookings = [];
  final List<Map<String, dynamic>> rawBookings = [];
  Map<String, Set<int>> _seatsByBusId = {};

  StreamSubscription<List<BusModel>>? _busesSub;
  StreamSubscription<Map<String, Set<int>>>? _seatsSub;
  StreamSubscription<List<Map<String, dynamic>>>? _bookingsSub;

  @override
  void onInit() {
    super.onInit();
    if (!Get.testMode) {
      isRestoringSession = true;
      restoreSession();
    }
  }

  @override
  void onClose() {
    _cancelStreams();
    super.onClose();
  }

  void _startStreams() {
    _cancelStreams();
    isLoadingData = true;
    _busesSub = _firestore.watchBuses().listen((items) {
      buses
        ..clear()
        ..addAll(items);
      _applyBookedSeats();
      if (buses.isNotEmpty && !buses.any((b) => b.id == selectedBusId)) {
        selectedBusId = buses.first.id;
      }
      isLoadingData = false;
      _syncAnalytics();
      update();
    }, onError: (e) => debugPrint('Buses stream error: $e'));

    _seatsSub = _firestore.watchUpcomingTripSeats(travelDate).listen((map) {
      _seatsByBusId = map;
      _applyBookedSeats();
      _syncAnalytics();
      update();
    }, onError: (e) => debugPrint('Trip seats stream error: $e'));

    _bookingsSub = _firestore.watchBookings().listen((docs) {
      rawBookings
        ..clear()
        ..addAll(docs);
      bookings
        ..clear()
        ..addAll(docs.map(AdminFirestoreService.mapBookingRow));
      _applyBookedSeats();
      _syncAnalytics();
      update();
    }, onError: (e) => debugPrint('Bookings stream error: $e'));

    if (Get.isRegistered<CouponsController>()) {
      Get.find<CouponsController>().startSync();
    }
    if (Get.isRegistered<NoticesController>()) {
      Get.find<NoticesController>().startSync();
    }
    if (Get.isRegistered<PaymentsController>()) {
      Get.find<PaymentsController>().loadFromFirestore();
    }
    if (Get.isRegistered<CounterAdminsController>() && isMainAdmin) {
      Get.find<CounterAdminsController>().startSync();
    }
    if (Get.isRegistered<SupportController>()) {
      Get.find<SupportController>().startSync();
    }
  }

  void _cancelStreams() {
    _busesSub?.cancel();
    _seatsSub?.cancel();
    _bookingsSub?.cancel();
  }

  void _applyBookedSeats() {
    for (final bus in buses) {
      final tripDate = bus.activeTripDate();
      final seats = Set<int>.from(
        _seatsByBusId['${bus.id}_$tripDate'] ?? const <int>{},
      );
      if (seats.isEmpty) {
        for (final b in rawBookings) {
          if ((b['status'] as String?)?.toLowerCase() == 'cancelled') continue;
          final bDate = (b['travelDate'] as String?) ?? '';
          if (bDate.isNotEmpty && bDate != tripDate) continue;
          final bBusId = (b['busId'] as String?) ?? '';
          final bBusName = (b['busName'] as String?) ?? '';
          final matchesBus = bBusId.isNotEmpty
              ? bBusId == bus.id
              : (bBusName.isNotEmpty && bBusName == bus.name);
          if (matchesBus) {
            final rawSeats = b['seats'];
            if (rawSeats is List) {
              seats.addAll(rawSeats.whereType<num>().map((n) => n.toInt()));
            }
          }
        }
      }
      bus.bookedSeatNumbers
        ..clear()
        ..addAll(seats);
      bus.booked = seats.length;
    }
  }

  void _syncAnalytics() {
    if (Get.isRegistered<AnalyticsController>()) {
      Get.find<AnalyticsController>().recompute(
        buses: buses,
        bookings: rawBookings,
      );
    }
  }

  void go(String next) {
    if (next == 'counter_admins' && !isMainAdmin) return;
    if (next != 'addbus') editingBus = null;
    if (next == 'addbus') editingBus = null;
    page = next;
    if (next == 'analytics' && (buses.isNotEmpty || rawBookings.isNotEmpty)) {
      _syncAnalytics();
    }
    if (isLoggedIn && !Get.testMode) {
      _sessionStorage.saveLastPage(next);
    }
    update();
  }

  void startEditBus(BusModel bus) {
    editingBus = bus;
    page = 'addbus';
    update();
  }

  Future<void> restoreSession() async {
    if (Get.testMode) return;
    try {
      final saved = await _sessionStorage.readSession();
      if (saved == null) return;

      final active = await _authService.restoreSignedInAdmin(fallback: saved);
      if (active == null) {
        await _sessionStorage.clearSession();
        return;
      }

      isLoggedIn = true;
      isMainAdmin = active.isMainAdmin;
      currentAdminName = active.name;
      currentAdminRole = active.role;
      currentAdminInitials = active.initials;

      final lastPage = await _sessionStorage.readLastPage();
      if (lastPage != null &&
          lastPage.isNotEmpty &&
          lastPage != 'addbus' &&
          (lastPage != 'counter_admins' || isMainAdmin)) {
        page = lastPage;
      } else {
        page = 'analytics';
      }

      await _sessionStorage.saveSession(active, lastPage: page);
      _startStreams();
    } finally {
      isRestoringSession = false;
      update();
    }
  }

  Future<String?> signIn(String email, String password) async {
    if (Get.testMode) {
      final clean = email.trim().toLowerCase();
      if (Get.isRegistered<CounterAdminsController>()) {
        final match = Get.find<CounterAdminsController>().admins.where(
          (a) =>
              a.email.toLowerCase() == clean &&
              a.password == password &&
              a.isActive,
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
      await _sessionStorage.saveSession(result, lastPage: page);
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
      if (Get.isRegistered<CouponsController>()) {
        Get.find<CouponsController>().stopSync();
      }
      if (Get.isRegistered<NoticesController>()) {
        Get.find<NoticesController>().stopSync();
      }
      if (Get.isRegistered<CounterAdminsController>()) {
        Get.find<CounterAdminsController>().stopSync();
      }
      if (Get.isRegistered<SupportController>()) {
        Get.find<SupportController>().stopSync();
      }
      await _sessionStorage.clearSession();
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

  bool isUpcomingBooking(Map<String, String> booking, [DateTime? now]) {
    if (booking['status'] == 'Cancelled') return false;
    final date = BusScheduleHelper.parseStorageDate(booking['travelDate']);
    final current = now ?? DateTime.now();
    if (date == null) return true;
    if (date.isBefore(BusScheduleHelper.dateOnly(current))) return false;
    if (date.isAfter(BusScheduleHelper.dateOnly(current))) return true;

    final departure = BusScheduleHelper.parseTimeMinutes(
      booking['departureTime'] ?? '',
    );
    if (departure == null) return true;
    final departureAt = DateTime(
      date.year,
      date.month,
      date.day,
      departure ~/ 60,
      departure % 60,
    );
    return departureAt.isAfter(current);
  }

  List<Map<String, String>> get upcomingBookings =>
      bookings.where(isUpcomingBooking).toList();

  void selectBus(BusModel bus) {
    selectedBusId = bus.id;
    selectedSeats.clear();
    update();
  }

  Future<void> removeBus(BusModel bus) async {
    await _firestore.deleteBus(bus.id);
    if (selectedBusId == bus.id) {
      selectedBusId = buses.isEmpty ? '' : buses.first.id;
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

  Future<void> toggleFleetSeat(BusModel bus, int seat) async {
    if (!bus.canIssueCounterTicket()) {
      showAdminSnackbar(
        'Counter Booking Locked',
        'Admin can only manage seats within 12h of departure (${bus.nextTripLabel()}).',
        isError: true,
      );
      return;
    }
    final nextSeats = Set<int>.from(bus.bookedSeatNumbers);
    nextSeats.contains(seat) ? nextSeats.remove(seat) : nextSeats.add(seat);
    await _firestore.setTripSeats(
      busId: bus.id,
      travelDate: bus.activeTripDate(),
      bookedSeats: nextSeats,
    );
  }

  Future<void> addBus(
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
    String duration = '',
    String distance = '',
    int? originalFare,
    int? discountAmount,
    int columns = 4,
    int lastRowSeats = 4,
    String imageUrl = '',
    int scheduleIntervalDays = 1,
    String scheduleStartDate = '',
    int advanceBookingDays = 15,
  }) async {
    final localId = 'bus_${DateTime.now().microsecondsSinceEpoch}';
    final bus = BusModel(
      id: localId,
      name: name,
      route: route,
      departure: departure,
      arrival: arrival,
      duration: duration,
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
      imageUrl: imageUrl,
      scheduleIntervalDays: scheduleIntervalDays,
      scheduleStartDate: scheduleStartDate,
      advanceBookingDays: advanceBookingDays,
    );
    if (Get.testMode) {
      buses.add(bus);
      selectedBusId = localId;
    } else {
      final createdId = await _firestore.addBus(bus);
      selectedBusId = createdId;
    }
    editingBus = null;
    page = 'fleet';
    update();
  }

  Future<void> updateBusDetails(BusModel updated) async {
    if (Get.testMode) {
      final index = buses.indexWhere((b) => b.id == updated.id);
      if (index != -1) buses[index] = updated;
    } else {
      await _firestore.updateBus(updated);
    }
    editingBus = null;
    selectedBusId = updated.id;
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
    await _firestore.updateBookingStatus(
      id,
      booking['status'] == 'Pending' ? 'confirmed' : 'pending',
    );
  }

  int preBookingCountForBus(BusModel bus) {
    final now = DateTime.now();
    var count = 0;
    for (final b in rawBookings) {
      if ((b['status'] as String?)?.toLowerCase() == 'cancelled') continue;
      final bDate = (b['travelDate'] as String?) ?? '';
      if (!BusScheduleHelper.isPreBooking(
        travelDateRaw: bDate,
        departureTime: bus.departure,
        now: now,
      )) {
        continue;
      }
      final bBusId = (b['busId'] as String?) ?? '';
      final bBusName = (b['busName'] as String?) ?? '';
      final matchesBus = bBusId.isNotEmpty
          ? bBusId == bus.id
          : (bBusName.isNotEmpty && bBusName == bus.name);
      if (matchesBus) {
        count++;
      }
    }
    return count;
  }

  Future<void> addBooking(String name, String phone, String method) async {
    if (buses.isEmpty || selectedSeats.isEmpty) return;
    final bus = buses.firstWhere(
      (b) => b.id == selectedBusId,
      orElse: () => buses.first,
    );
    if (!bus.canIssueCounterTicket()) {
      showAdminSnackbar(
        'Counter Booking Locked',
        'Cash tickets open 12h before departure (${bus.nextTripLabel()}).',
        isError: true,
      );
      return;
    }
    await _firestore.createPosBooking(
      bus: bus,
      travelDate: bus.activeTripDate(),
      seats: selectedSeats.toList()..sort(),
      passengerName: name,
      passengerPhone: phone,
      paymentMethod: method,
    );
    selectedSeats.clear();
    update();
  }
}
