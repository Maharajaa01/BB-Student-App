import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// One saved response with when it was fetched.
class CacheEntry {
  const CacheEntry(this.json, this.savedAt);

  final Map<String, dynamic> json;
  final DateTime savedAt;
}

/// Last successful response per (endpoint, student, month), for an instant
/// first paint and for offline viewing. Never holds the token.
class CacheStore {
  CacheStore(this._prefs);

  final SharedPreferences _prefs;
  static const _prefix = 'cache:';

  static String key(String endpoint, [String? student, String? month]) =>
      [endpoint, student ?? '-', month ?? '-'].join('|');

  CacheEntry? read(String key) {
    final raw = _prefs.getString('$_prefix$key');
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final saved = DateTime.tryParse('${decoded['at']}');
      final data = decoded['data'];
      if (saved == null || data is! Map) return null;
      return CacheEntry(Map<String, dynamic>.from(data), saved);
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String key, Map<String, dynamic> json) async {
    try {
      await _prefs.setString(
        '$_prefix$key',
        jsonEncode({'at': DateTime.now().toIso8601String(), 'data': json}),
      );
    } catch (_) {
      // A cache write failing must never break a screen.
    }
  }

  Future<void> clear() async {
    for (final k in _prefs.getKeys().where((k) => k.startsWith(_prefix)).toList()) {
      await _prefs.remove(k);
    }
  }
}
