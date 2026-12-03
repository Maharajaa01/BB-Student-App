import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/application/session.dart';
import '../../features/home/application/children.dart';
import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../api/interceptors.dart';
import '../notifications/local_notifications.dart';
import '../storage/cache_store.dart';
import '../storage/prefs.dart';
import '../storage/secure_store.dart';

/// Overridden in main() with the instance loaded before the first frame.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

final secureStoreProvider = Provider<SecureStore>((ref) => SecureStore());

final packageInfoProvider = Provider<PackageInfo>(
  (ref) => PackageInfo(appName: 'BB Academy', packageName: '', version: '1.0.0', buildNumber: '1'),
);

final cacheStoreProvider = Provider<CacheStore>((ref) => CacheStore(ref.watch(sharedPreferencesProvider)));

final appPrefsProvider = Provider<AppPrefs>((ref) => AppPrefs(ref.watch(sharedPreferencesProvider)));

final notificationsProvider = Provider<ReminderNotifications>((ref) => ReminderNotifications());

final dioProvider = Provider<Dio>(createDio);

/// The app's Dio: base options, auth header, 401/403 handling, debug log.
/// Tests override [dioProvider] with this plus a fake HTTP adapter.
Dio createDio(Ref ref) {
  final dio = Dio(ApiClient.baseOptions());
  final secure = ref.watch(secureStoreProvider);
  final prefs = ref.watch(appPrefsProvider);
  dio.interceptors.add(
    AuthInterceptor(
      tokenOf: () => secure.token,
      isStaff: () => prefs.isStaff,
      onUnauthorized: (error) {
        final message = ApiException.fromDioError(error).message;
        // Runs after the failing request returns; the session decides what to do.
        Future.microtask(() => ref.read(sessionProvider.notifier).expire(message));
      },
      onForbidden: (_) {
        // Staff have no children list; their screens show the message.
        if (prefs.isStaff) return;
        Future.microtask(() => ref.read(childrenProvider.notifier).refresh());
      },
    ),
  );
  if (kDebugMode) dio.interceptors.add(SafeLogInterceptor());
  return dio;
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(ref.watch(dioProvider)));

/// True while the phone reports no network at all.
final offlineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  bool offline(List<ConnectivityResult> r) => r.isEmpty || r.every((c) => c == ConnectivityResult.none);
  try {
    yield offline(await connectivity.checkConnectivity());
  } catch (_) {
    yield false;
  }
  yield* connectivity.onConnectivityChanged.map(offline);
});
