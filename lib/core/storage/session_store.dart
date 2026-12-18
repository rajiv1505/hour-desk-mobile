import 'dart:convert';
import 'package:get_storage/get_storage.dart';

/// Keeps the session (access + refresh token, the signed-in user) and small app preferences.
class SessionStore {
  SessionStore._();
  static final GetStorage _box = GetStorage();
  static const _access = 'accessToken';
  static const _refresh = 'refreshToken';
  static const _expires = 'accessExpiresAt';
  static const _user = 'user';

  static String? get accessToken => _box.read<String>(_access);
  static String? get refreshToken => _box.read<String>(_refresh);
  static bool get isLoggedIn => (refreshToken ?? '').isNotEmpty || (accessToken ?? '').isNotEmpty;

  /// True when the access token is missing or ends within a minute.
  static bool get accessExpired {
    final at = _box.read<int>(_expires);
    if ((accessToken ?? '').isEmpty || at == null) return true;
    return DateTime.now().millisecondsSinceEpoch > at - 60000;
  }

  static Map<String, dynamic>? get user {
    final raw = _box.read<String>(_user);
    if (raw == null) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveTokens({required String access, required int expiresIn, String? refresh}) async {
    await _box.write(_access, access);
    await _box.write(_expires, DateTime.now().millisecondsSinceEpoch + expiresIn * 1000);
    if (refresh != null && refresh.isNotEmpty) await _box.write(_refresh, refresh);
  }

  static Future<void> saveUser(Map<String, dynamic> user) => _box.write(_user, jsonEncode(user));

  static Future<void> clear() async {
    for (final k in [_access, _refresh, _expires, _user]) {
      await _box.remove(k);
    }
  }

  static bool flag(String key, {bool fallback = true}) => _box.read<bool>(key) ?? fallback;
  static Future<void> setFlag(String key, bool value) => _box.write(key, value);
}
