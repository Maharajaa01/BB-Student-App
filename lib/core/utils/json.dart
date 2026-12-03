import 'ist.dart';

typedef JsonMap = Map<String, dynamic>;

/// A forgiving reader over a decoded JSON object.
///
/// Every server field may be missing, null, or arrive in a slightly different
/// type than documented (0/1 instead of a bool, "12.5" instead of 12.5). The
/// app must never crash on that, so all models read through this class instead
/// of casting.
class J {
  const J(this.raw);

  /// Wraps anything: a non-map becomes an empty object.
  factory J.of(Object? value) {
    if (value is Map<String, dynamic>) return J(value);
    if (value is Map) return J(value.map((k, v) => MapEntry('$k', v)));
    return const J({});
  }

  final JsonMap raw;

  bool get isEmpty => raw.isEmpty;
  bool has(String key) => raw[key] != null;

  /// Trimmed string; empty strings read as null.
  String? str(String key) {
    final v = raw[key];
    if (v == null) return null;
    final s = (v is String ? v : '$v').trim();
    return s.isEmpty ? null : s;
  }

  num? number(String key) {
    final v = raw[key];
    if (v is num) return v;
    if (v is bool) return v ? 1 : 0;
    if (v is String) return num.tryParse(v.trim());
    return null;
  }

  double? dbl(String key) => number(key)?.toDouble();

  int? integer(String key) => number(key)?.round();

  /// true, 1, "1", "true", "yes" are true. Anything else (including missing) is [fallback].
  bool boolean(String key, {bool fallback = false}) {
    final v = raw[key];
    if (v == null) return fallback;
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final s = v.trim().toLowerCase();
      if (s == 'true' || s == 'yes' || s == '1') return true;
      if (s == 'false' || s == 'no' || s == '0' || s.isEmpty) return false;
    }
    return fallback;
  }

  /// A nested object, or an empty one.
  J obj(String key) => J.of(raw[key]);

  /// A nested object, or null when missing or not an object.
  J? objOrNull(String key) => raw[key] is Map ? J.of(raw[key]) : null;

  List<J> list(String key) {
    final v = raw[key];
    if (v is! List) return const [];
    return [for (final e in v) if (e is Map) J.of(e)];
  }

  List<String> strings(String key) {
    final v = raw[key];
    if (v is! List) return const [];
    return [
      for (final e in v)
        if (e != null && '$e'.trim().isNotEmpty) '$e'.trim(),
    ];
  }

  /// A calendar date ("YYYY-MM-DD", or the date part of a datetime).
  DateTime? date(String key) => Ist.parseDate(str(key));

  /// A server datetime, which is IST wall-clock time, as an absolute instant.
  DateTime? dateTime(String key) => Ist.parseDateTime(str(key));

  /// "HH:MM" or "HH:MM:SS", kept as a [TimeOfDayValue].
  TimeOfDayValue? time(String key) => TimeOfDayValue.tryParse(str(key));

  /// Parses each element of a list with [parse].
  List<T> listOf<T>(String key, T Function(J) parse) => [for (final j in list(key)) parse(j)];
}

/// A wall-clock time with no date ("19:30"). Kept separate from DateTime so it
/// never shifts with the phone's time zone.
class TimeOfDayValue {
  const TimeOfDayValue(this.hour, this.minute);

  final int hour;
  final int minute;

  static TimeOfDayValue? tryParse(String? s) {
    if (s == null) return null;
    final m = RegExp(r'^\s*(\d{1,2}):(\d{2})').firstMatch(s);
    if (m == null) return null;
    final h = int.parse(m.group(1)!);
    final mi = int.parse(m.group(2)!);
    if (h > 23 || mi > 59) return null;
    return TimeOfDayValue(h, mi);
  }

  @override
  bool operator ==(Object other) =>
      other is TimeOfDayValue && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
