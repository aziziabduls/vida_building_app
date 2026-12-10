import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vida_building_app/common/models/auth_session.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override di main()'),
);

final authStorageProvider = Provider<AuthStorage>(
  (ref) => AuthStorage(ref.watch(sharedPreferencesProvider)),
);

class AuthStorage {
  AuthStorage(this._prefs);

  static const _sessionKey = 'auth_session';
  static const _languageKey = 'app_language';

  final SharedPreferences _prefs;
  AuthSession? _memorySession;

  String? get accessToken => readSession()?.accessToken;

  AuthSession? readSession() {
    final cached = _memorySession;
    if (cached != null) {
      if (cached.isSessionExpired) {
        _memorySession = null;
        _prefs.remove(_sessionKey);
        return null;
      }
      return cached;
    }

    final raw = _prefs.getString(_sessionKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        _prefs.remove(_sessionKey);
        return null;
      }
      final session = AuthSession.fromJson(decoded);
      if (session.isSessionExpired) {
        _prefs.remove(_sessionKey);
        return null;
      }
      _memorySession = session;
      return session;
    } catch (_) {
      _prefs.remove(_sessionKey);
      return null;
    }
  }

  Future<void> saveSession(
    AuthSession session, {
    bool persist = true,
  }) async {
    _memorySession = session;
    if (persist) {
      await _prefs.setString(_sessionKey, jsonEncode(session.toJson()));
    } else {
      await _prefs.remove(_sessionKey);
    }
  }

  Future<void> clearSession() async {
    _memorySession = null;
    await _prefs.remove(_sessionKey);
  }

  String? readLanguageCode() => _prefs.getString(_languageKey);

  Future<void> saveLanguageCode(String code) async {
    await _prefs.setString(_languageKey, code);
  }
}
