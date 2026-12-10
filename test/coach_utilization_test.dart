import 'package:bus_ticket_booking_admin/features/admin/models/bus_model.dart';
import 'package:bus_ticket_booking_admin/features/analytics/models/analytics_helpers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('buildCoachUtilization shows 5 buses sorted by earliest departure with duration', () {
    final now = DateTime(2026, 12, 10, 14, 0);
    final buses = [
      BusModel(id: 'b1', name: 'C1', route: 'Dhaka -> Cox\'s Bazar', departure: '10:00 PM', duration: '8h 00m', fare: 1200, seats: 40),
      BusModel(id: 'b2', name: 'C2', route: 'Dhaka -> Sylhet', departure: '07:00 AM', duration: '7h 00m', fare: 800, seats: 40),
      BusModel(id: 'b3', name: 'C3', route: 'Dhaka -> Chattogram', departure: '03:00 PM', duration: '6h 00m', fare: 900, seats: 40),
      BusModel(id: 'b4', name: 'C4', route: 'Bandarban -> Bandarban', departure: '12:00 PM', duration: '3h 00m', fare: 500, seats: 40),
      BusModel(id: 'b5', name: 'C5', route: 'Chattogram -> Dhaka', departure: '08:00 PM', duration: '9h 00m', fare: 950, seats: 40),
      BusModel(id: 'b6', name: 'C6', route: 'Rajshahi -> Dhaka', departure: '11:30 PM', duration: '5h 00m', fare: 750, seats: 40),
    ];

    final items = buildCoachUtilization(buses, now: now);

    expect(items.length, 5);
    expect(items[0].route, 'Dhaka -> Chattogram');
    expect(items[0].remainingTime, '1h 00m 00s');
    expect(items[1].route, 'Chattogram -> Dhaka');
    expect(items[1].remainingTime, '6h 00m 00s');
    expect(items[2].route, 'Dhaka -> Cox\'s Bazar');
    expect(items[3].route, 'Rajshahi -> Dhaka');
    expect(items[4].route, 'Dhaka -> Sylhet');
  });
}
