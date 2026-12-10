import 'package:bb_academy_parent/app/app.dart';
import 'package:bb_academy_parent/core/data/providers.dart';
import 'package:bb_academy_parent/core/location/location_service.dart';
import 'package:bb_academy_parent/core/storage/secure_store.dart';
import 'package:bb_academy_parent/core/utils/ist.dart';
import 'package:bb_academy_parent/features/reached_home/presentation/confirm_flow.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';

/// Keeps the token in memory instead of the keystore.
class MemorySecureStore extends SecureStore {
  MemorySecureStore([this._memory]);

  String? _memory;

  @override
  String? get token => _memory;

  @override
  Future<String?> loadToken() async => _memory;

  @override
  Future<void> saveToken(String token) async => _memory = token;

  @override
  Future<void> clearToken() async => _memory = null;

  @override
  Future<String> deviceId() async => 'test-device';
}

/// Always at home, with permission already granted.
class FakeLocation extends LocationService {
  const FakeLocation();

  @override
  Future<bool> canAsk() async => false;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<LocationResult> current({
    Duration timeout = const Duration(seconds: 8),
    Duration? maxAge,
    bool request = true,
  }) async =>
      LocationResult.ok(
        Position(
          latitude: 13.05,
          longitude: 80.21,
          timestamp: DateTime.now(),
          accuracy: 12,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        ),
      );
}

/// 3 Dec 2026, 8:10 PM IST: after class, Reached Home is pending.
final testNow = DateTime.utc(2026, 12, 3, 14, 40);

/// Pumps the whole app (router, theme, l10n) against [api].
Future<MemorySecureStore> pumpApp(
  WidgetTester tester,
  FakeApi api, {
  String? token,
  Map<String, Object> prefs = const {},
  LocationService location = const FakeLocation(),
  Size size = const Size(390, 844),
  List<Override> overrides = const [],
}) async {
  Ist.clock = () => testNow;
  // A phone, not the default 800x600 test surface.
  tester.view
    ..devicePixelRatio = 3
    ..physicalSize = size * 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final sharedPrefs = await SharedPreferences.getInstance();
  final secure = MemorySecureStore(token);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPrefs),
        secureStoreProvider.overrideWithValue(secure),
        dioProvider.overrideWith((ref) => createDio(ref)..httpClientAdapter = api),
        offlineProvider.overrideWith((ref) => Stream.value(false)),
        locationServiceProvider.overrideWithValue(location),
        ...overrides,
      ],
      child: const BBParentApp(),
    ),
  );
  return secure;
}

/// Pumps frames until [finder] matches (the app has timers, so no pumpAndSettle),
/// then lets sheet / page animations finish so taps land.
Future<void> pumpUntil(WidgetTester tester, Finder finder, {int maxFrames = 100}) async {
  for (var i = 0; i < maxFrames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    // Real file I/O (receipt downloads) only completes outside the fake clock.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    if (finder.evaluate().isNotEmpty) {
      for (var j = 0; j < 8; j++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      return;
    }
  }
  throw TestFailure('Timed out waiting for $finder');
}
