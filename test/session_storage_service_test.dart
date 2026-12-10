import 'package:bus_ticket_booking_admin/core/services/session_storage_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('saves and restores main admin session securely', () async {
    final service = SessionStorageService();
    const session = AdminSessionData(
      uid: 'uid_main_1',
      email: 'main@raibus.com',
      isMainAdmin: true,
      name: 'Main Admin',
      role: 'Main Admin',
      initials: 'MA',
    );

    await service.saveSession(session, lastPage: 'fleet');

    expect(await service.isLoggedInFlag(), isTrue);
    expect(await service.readLastPage(), 'fleet');

    final restored = await service.readSession();
    expect(restored, isNotNull);
    expect(restored!.uid, 'uid_main_1');
    expect(restored.email, 'main@raibus.com');
    expect(restored.isMainAdmin, isTrue);
    expect(restored.role, 'Main Admin');
    expect(restored.initials, 'MA');
  });

  test('saves, restores, and clears sub admin session', () async {
    final service = SessionStorageService();
    const session = AdminSessionData(
      uid: 'uid_sub_1',
      email: 'counter@raibus.com',
      isMainAdmin: false,
      name: 'Dhaka Counter',
      role: 'Sub Admin',
      initials: 'SA',
    );

    await service.saveSession(session, lastPage: 'bookings');
    final restored = await service.readSession();
    expect(restored, isNotNull);
    expect(restored!.isMainAdmin, isFalse);
    expect(restored.name, 'Dhaka Counter');
    expect(restored.role, 'Sub Admin');

    await service.clearSession();
    expect(await service.isLoggedInFlag(), isFalse);
    expect(await service.readLastPage(), isNull);
    expect(await service.readSession(), isNull);
  });
}
