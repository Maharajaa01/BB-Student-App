import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/endpoints.dart';
import '../../../core/data/providers.dart';
import '../../../core/utils/json.dart';
import '../../auth/data/auth_repository.dart';

/// Days away at which Home shows the "check on your child" popup. The server
/// sends its own value; this is used when it cannot be reached.
const awayReminderDays = 7;

final appOpenTrackerProvider = Provider<AppOpenTracker>((ref) => AppOpenTracker(ref));

/// Tells the academy each time the parent opens the app (Parent App Activity
/// report), and says whether they had been away long enough to be reminded.
class AppOpenTracker {
  AppOpenTracker(this._ref);

  final Ref _ref;
  DateTime? _lastCall;

  /// The days the parent was away when the reminder is due, else null.
  ///
  /// The server decides from every phone on the number. If it cannot be
  /// reached (offline, or a server without the endpoint), this phone's own
  /// record decides instead. Never throws.
  Future<int?> recordOpen() async {
    final now = DateTime.now();
    // Flipping between apps: the server ignores repeats anyway.
    if (_lastCall != null && now.difference(_lastCall!) < const Duration(minutes: 1)) return null;
    _lastCall = now;

    final prefs = _ref.read(appPrefsProvider);
    final previous = prefs.lastOpenedAt;
    await prefs.setLastOpenedAt(now);

    try {
      final json = J.of(await _ref.read(apiClientProvider).post(Endpoints.recordOpen, body: {
        'platform': kIsWeb ? 'web' : (defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android'),
        'app_version': _ref.read(packageInfoProvider).version,
        'device_name': await AuthRepository.deviceName(),
      }));
      return json.boolean('show_reminder') ? json.integer('days_away') : null;
    } catch (_) {
      if (previous == null) return null;
      final days = _calendarDays(previous, now);
      return days >= awayReminderDays ? days : null;
    }
  }

  static int _calendarDays(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
}
