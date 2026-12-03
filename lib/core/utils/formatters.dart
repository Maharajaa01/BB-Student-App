import 'package:intl/intl.dart';

import 'ist.dart';
import 'json.dart';

/// Money, dates and times, the way parents in Chennai read them.
abstract final class Fmt {
  static String get _locale => Intl.defaultLocale ?? 'en_IN';

  /// The locale for dates: Tamil month names in Tamil, else Indian English.
  static String get _dateLocale => _locale.startsWith('ta') ? 'ta' : 'en_IN';

  /// ₹3,000 or ₹1,25,000.50 (paise only when there are any).
  static String money(num? amount) {
    final v = amount ?? 0;
    final whole = v == v.roundToDouble();
    return NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: whole ? 0 : 2)
        .format(v);
  }

  /// 24 Oct 2026
  static String date(DateTime? d) => d == null ? '' : _df('d MMM yyyy', d);

  /// 24 Oct
  static String shortDate(DateTime? d) => d == null ? '' : _df('d MMM', d);

  /// Fri, 24 Oct
  static String weekdayDate(DateTime? d) =>
      d == null ? '' : _df('EEE, d MMM', d);

  /// November 2026
  static String monthYear(DateTime? d) => d == null ? '' : _df('MMMM yyyy', d);

  /// Nov
  static String monthShort(DateTime? d) => d == null ? '' : _df('MMM', d);

  /// "2026-11" -> "November 2026"
  static String monthKey(String? key) {
    final d = Ist.parseMonth(key);
    return d == null ? (key ?? '') : monthYear(d);
  }

  /// 7:30 PM for an instant, shown in IST.
  static String timeOfInstant(DateTime? instant) {
    if (instant == null) return '';
    return _clock(Ist.wallClock(instant).hour, Ist.wallClock(instant).minute);
  }

  /// 7:30 PM for "19:30".
  static String time(TimeOfDayValue? t) => t == null ? '' : _clock(t.hour, t.minute);

  static String timeString(String? hhmm) => time(TimeOfDayValue.tryParse(hhmm));

  /// 24 Oct 2026, 7:52 PM (IST)
  static String dateTime(DateTime? instant) {
    if (instant == null) return '';
    final wall = Ist.wallClock(instant);
    return '${date(DateTime(wall.year, wall.month, wall.day))}, ${_clock(wall.hour, wall.minute)}';
  }

  /// Never throws: falls back to plain English if a locale's data is missing.
  static String _df(String pattern, DateTime d) {
    try {
      return DateFormat(pattern, _dateLocale).format(d);
    } catch (_) {
      return DateFormat(pattern, 'en').format(d);
    }
  }

  static String _clock(int hour, int minute) {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final suffix = hour < 12 ? 'AM' : 'PM';
    return '$h12:${minute.toString().padLeft(2, '0')} $suffix';
  }

  /// 92.5 -> "92.5%", 100.0 -> "100%".
  static String percent(num? value) {
    if (value == null) return '–';
    final v = value.toDouble();
    return v == v.roundToDouble() ? '${v.round()}%' : '${v.toStringAsFixed(1)}%';
  }

  /// 18.0 -> "18", 17.5 -> "17.5".
  static String number(num? value) {
    if (value == null) return '–';
    final v = value.toDouble();
    return v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);
  }

  /// 340 -> "340 m", 2450 -> "2.5 km".
  static String distance(num metres) =>
      metres < 1000 ? '${metres.round()} m' : '${(metres / 1000).toStringAsFixed(1)} km';

  /// 5 -> "5th", 1 -> "1st".
  static String ordinal(int n) {
    if (n % 100 >= 11 && n % 100 <= 13) return '${n}th';
    return switch (n % 10) { 1 => '${n}st', 2 => '${n}nd', 3 => '${n}rd', _ => '${n}th' };
  }

  /// "Lakshmi Priya" -> "LP"
  static String initials(String? name) {
    final parts = (name ?? '').trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters(1).toUpperCase();
    return (parts.first.characters(1) + parts.last.characters(1)).toUpperCase();
  }

  static String firstName(String? name) {
    final parts = (name ?? '').trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? '' : parts.first;
  }
}

extension on String {
  String characters(int count) => isEmpty ? '' : String.fromCharCodes(runes.take(count));
}
