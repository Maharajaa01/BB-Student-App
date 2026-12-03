import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../utils/ist.dart';

/// The evening "Has {name} reached home?" reminder, scheduled on the phone.
/// No server push is needed: the time comes from `remind_at`.
class ReminderNotifications {
  ReminderNotifications([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  final _taps = StreamController<String>.broadcast();
  bool _ready = false;
  late tz.Location _ist;

  static const _channelId = 'reached_home';

  /// Student ids from tapped reminders while the app is running.
  Stream<String> get taps => _taps.stream;

  /// The student whose reminder opened the app from closed, if any.
  String? launchStudent;

  Future<void> init({required String channelName, required String channelDescription}) async {
    if (_ready) return;
    try {
      tzdata.initializeTimeZones();
      _ist = tz.getLocation(Ist.zoneName);
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@drawable/ic_notification'),
          iOS: DarwinInitializationSettings(
            // Asked later, after sign-in, with an explainer first.
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          final student = response.payload;
          if (student != null && student.isNotEmpty) _taps.add(student);
        },
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        launchStudent = launch?.notificationResponse?.payload;
      }
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            AndroidNotificationChannel(
              _channelId,
              channelName,
              description: channelDescription,
              importance: Importance.high,
            ),
          );
      _ready = true;
    } catch (e) {
      debugPrint('[notifications] init failed: $e');
    }
  }

  /// Shows the system prompt (Android 13+ / iOS). Returns whether allowed.
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final android =
            _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        return await android?.requestNotificationsPermission() ?? true;
      }
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
        return await ios?.requestPermissions(alert: true, badge: false, sound: true) ?? false;
      }
    } catch (_) {}
    return false;
  }

  /// Stable per child per day, so rescheduling replaces rather than duplicates.
  static int idFor(String student, String dateKey) {
    // FNV-1a, 31-bit: String.hashCode is not guaranteed stable across runs.
    var hash = 0x811c9dc5;
    for (final unit in '$student|$dateKey'.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }

  Future<void> scheduleReachedHome({
    required String student,
    required String dateKey,
    required DateTime remindAt,
    required String title,
    required String body,
    required String channelName,
  }) async {
    if (!_ready) return;
    if (!remindAt.isAfter(DateTime.now())) return;
    final id = idFor(student, dateKey);
    try {
      var mode = AndroidScheduleMode.inexactAllowWhileIdle;
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final android =
            _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        if (await android?.canScheduleExactNotifications() ?? false) {
          mode = AndroidScheduleMode.exactAllowWhileIdle;
        }
      }
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(remindAt, _ist),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            channelName,
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.reminder,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(presentAlert: true, presentSound: true),
        ),
        androidScheduleMode: mode,
        payload: student,
      );
    } catch (e) {
      debugPrint('[notifications] schedule failed: $e');
    }
  }

  Future<void> cancelReachedHome(String student, String dateKey) async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id: idFor(student, dateKey));
    } catch (_) {}
  }

  Future<void> cancelAll() async {
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
