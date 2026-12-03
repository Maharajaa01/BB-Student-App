/// India Standard Time helpers.
///
/// The server sends datetimes as IST wall-clock strings with no offset. The
/// app turns them into absolute instants (UTC [DateTime]s) so comparisons with
/// [DateTime.now] are right whatever zone the phone is in, and converts back to
/// IST only for display.
abstract final class Ist {
  static const Duration offset = Duration(hours: 5, minutes: 30);
  static const String zoneName = 'Asia/Kolkata';

  static final RegExp _dateRe = RegExp(r'^(\d{4})-(\d{2})-(\d{2})');
  static final RegExp _dateTimeRe =
      RegExp(r'^(\d{4})-(\d{2})-(\d{2})[ T](\d{2}):(\d{2})(?::(\d{2})(?:\.(\d{1,6}))?)?');

  /// "2026-10-24" (or a datetime's date part) as a date-only local DateTime.
  static DateTime? parseDate(String? s) {
    if (s == null) return null;
    final m = _dateRe.firstMatch(s.trim());
    if (m == null) return null;
    return DateTime(int.parse(m.group(1)!), int.parse(m.group(2)!), int.parse(m.group(3)!));
  }

  /// "2026-10-24 19:52:10.123456" in IST, as a UTC instant.
  static DateTime? parseDateTime(String? s) {
    if (s == null) return null;
    final m = _dateTimeRe.firstMatch(s.trim());
    if (m == null) {
      // A bare date: midnight IST.
      final d = parseDate(s);
      return d == null ? null : DateTime.utc(d.year, d.month, d.day).subtract(offset);
    }
    int g(int i) => int.tryParse(m.group(i) ?? '') ?? 0;
    final micro = (m.group(7) ?? '').padRight(6, '0');
    return DateTime.utc(g(1), g(2), g(3), g(4), g(5), g(6), 0, int.tryParse(micro) ?? 0)
        .subtract(offset);
  }

  /// The IST wall clock for an instant (fields read as IST; the object is UTC-flagged).
  static DateTime wallClock(DateTime instant) => instant.toUtc().add(offset);

  /// The current instant. Tests pin it for stable goldens.
  static DateTime Function() clock = DateTime.now;

  /// Now, as IST wall clock.
  static DateTime now() => wallClock(clock());

  /// Today's date in IST.
  static DateTime today() {
    final n = now();
    return DateTime(n.year, n.month, n.day);
  }

  /// "2026-11" for the current IST month.
  static String currentMonthKey() => monthKey(today());

  static String monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

  static String dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// "2026-11" -> DateTime(2026, 11, 1).
  static DateTime? parseMonth(String? key) {
    if (key == null) return null;
    final m = RegExp(r'^(\d{4})-(\d{2})').firstMatch(key);
    if (m == null) return null;
    return DateTime(int.parse(m.group(1)!), int.parse(m.group(2)!));
  }
}
