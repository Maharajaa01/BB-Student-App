import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/data/providers.dart';
import 'core/notifications/local_notifications.dart';
import 'core/storage/secure_store.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Everything the first frame needs, loaded in parallel.
  final secure = SecureStore();
  final notifications = ReminderNotifications();
  final results = await Future.wait<Object?>([
    SharedPreferences.getInstance(),
    PackageInfo.fromPlatform(),
    secure.loadToken(),
    // Date formats for en_IN and ta (Material only loads the bare language).
    initializeDateFormatting(),
  ]);
  final prefs = results[0]! as SharedPreferences;
  final packageInfo = results[1]! as PackageInfo;

  final code = prefs.getString('locale') ?? PlatformDispatcher.instance.locale.languageCode;
  final strings = lookupAppLocalizations(Locale(code == 'ta' ? 'ta' : 'en'));
  await notifications.init(
    channelName: strings.reminderChannelName,
    channelDescription: strings.reminderChannelDescription,
  );

  if (kReleaseMode) {
    // No token or personal data reaches the console in release builds.
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  runApp(
    ProviderScope(
      // Screens show their own Retry; no silent background retries.
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        secureStoreProvider.overrideWithValue(secure),
        packageInfoProvider.overrideWithValue(packageInfo),
        notificationsProvider.overrideWithValue(notifications),
      ],
      child: const BBParentApp(),
    ),
  );
}
