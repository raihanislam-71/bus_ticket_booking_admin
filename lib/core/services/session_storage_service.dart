import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted admin/sub-admin session payload stored in secure storage.
class AdminSessionData {
  const AdminSessionData({
    required this.uid,
    required this.email,
    required this.isMainAdmin,
    required this.name,
    required this.role,
    required this.initials,
  });

  final String uid;
  final String email;
  final bool isMainAdmin;
  final String name;
  final String role;
  final String initials;

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
        'isMainAdmin': isMainAdmin,
        'name': name,
        'role': role,
        'initials': initials,
      };

  factory AdminSessionData.fromJson(Map<String, dynamic> json) =>
      AdminSessionData(
        uid: (json['uid'] as String?) ?? '',
        email: (json['email'] as String?) ?? '',
        isMainAdmin: json['isMainAdmin'] == true,
        name: (json['name'] as String?) ?? 'Admin',
        role: (json['role'] as String?) ?? 'Sub Admin',
        initials: (json['initials'] as String?) ?? 'SA',
      );
}

/// Persists login state in SharedPreferences and sensitive session identity
/// in FlutterSecureStorage so main admins and sub-admins stay signed in.
class SessionStorageService {
  SessionStorageService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static const String _prefIsLoggedIn = 'admin_is_logged_in';
  static const String _prefLastPage = 'admin_last_page';
  static const String _secureSessionKey = 'admin_session_payload';

  final FlutterSecureStorage _secureStorage;

  Future<void> saveSession(
    AdminSessionData session, {
    String? lastPage,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefIsLoggedIn, true);
      if (lastPage != null && lastPage.isNotEmpty) {
        await prefs.setString(_prefLastPage, lastPage);
      }
      await _secureStorage.write(
        key: _secureSessionKey,
        value: jsonEncode(session.toJson()),
      );
    } catch (e) {
      debugPrint('SessionStorageService.saveSession error: $e');
    }
  }

  Future<void> saveLastPage(String page) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_prefIsLoggedIn) == true) {
        await prefs.setString(_prefLastPage, page);
      }
    } catch (e) {
      debugPrint('SessionStorageService.saveLastPage error: $e');
    }
  }

  Future<bool> isLoggedInFlag() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_prefIsLoggedIn) ?? false;
    } catch (e) {
      debugPrint('SessionStorageService.isLoggedInFlag error: $e');
      return false;
    }
  }

  Future<String?> readLastPage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_prefLastPage);
    } catch (e) {
      debugPrint('SessionStorageService.readLastPage error: $e');
      return null;
    }
  }

  Future<AdminSessionData?> readSession() async {
    try {
      final loggedIn = await isLoggedInFlag();
      if (!loggedIn) return null;
      final raw = await _secureStorage.read(key: _secureSessionKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final session = AdminSessionData.fromJson(decoded);
      if (session.uid.isEmpty) return null;
      return session;
    } catch (e) {
      debugPrint('SessionStorageService.readSession error: $e');
      return null;
    }
  }

  Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefIsLoggedIn);
      await prefs.remove(_prefLastPage);
      await _secureStorage.delete(key: _secureSessionKey);
    } catch (e) {
      debugPrint('SessionStorageService.clearSession error: $e');
    }
  }
}
