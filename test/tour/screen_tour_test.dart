import 'dart:async';
import 'dart:io';

import 'package:bb_academy_parent/app/app.dart';
import 'package:bb_academy_parent/app/router.dart';
import 'package:bb_academy_parent/design/components/app_nav_bar.dart';
import 'package:bb_academy_parent/features/academics/application/academics_tab.dart';
import 'package:bb_academy_parent/features/rank/application/rank_providers.dart';
import 'package:dio/dio.dart' show RequestOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart' as fx;
import '../helpers/harness.dart';
import '../helpers/routes.dart';

/// Visits every screen of the signed-in app in several set-ups. Fails on any
/// exception or layout overflow. With TOUR_DIR set, also saves a screenshot of
/// each screen there for a visual check:
///   TOUR_DIR=/tmp/tour flutter test test/tour
final tourDir = Platform.environment['TOUR_DIR'];

/// TOUR_HEIGHT=1800 captures long screens whole.
final tourSize = Size(390, double.tryParse(Platform.environment['TOUR_HEIGHT'] ?? '') ?? 844);

Map<String, FakeResponse Function(RequestOptions)> tourRoutes() => {
      ...appRoutes(twoChildren: true),
      'reached_home.get_history': (_) => FakeResponse.json({
            'student': fx.childCard(fx.studentA, 'Priya Raman', '8th'),
            'month': '2026-12',
            'confirmed_days': 2,
            'average_minutes_to_home': 21,
            'days': [
              {
                'date': '2026-12-02',
                'confirmed_at': '2026-12-02 19:48:00',
                'tuition_end_time': '19:30',
                'minutes_after_end': 18,
                'confirmed_by_relation': 'Mother',
                'location_check': 'At home',
                'distance_from_home': 12,
              },
              {
                'date': '2026-12-01',
                'confirmed_at': '2026-12-01 19:55:00',
                'tuition_end_time': '19:30',
                'minutes_after_end': 25,
                'confirmed_by_relation': 'Father',
                'location_check': 'Away from home',
                'distance_from_home': 2400,
              },
            ],
          }),
      'fees.get_receipts': (_) => FakeResponse.json({
            'student': fx.childCard(fx.studentA, 'Priya Raman', '8th'),
            'receipts': [
              for (var i = 0; i < 3; i++)
                {
                  ...(fx.fees['recent_receipts']! as List).first as Map<String, dynamic>,
                  'receipt_no': 'FI-2026-0012$i',
                },
            ],
          }),
      'class_tests.get_test': (_) => const FakeResponse.json({
            'test': {
              'test_id': 'SPT-1',
              'date': '2026-12-01',
              'subjects': ['Mathematics'],
              'covered': 'Chapter 3: Fractions and decimals, exercises 3.1 to 3.4',
              'result': 'Full Mark',
              'style': 'success',
              'marks_obtained': 20.0,
              'total_marks': 20.0,
              'pass_marks': 10.0,
              'percentage': 100.0,
              'remarks': 'Excellent work, all steps shown.',
            },
          }),
      'account.get_account': (_) => FakeResponse.json({
            'parent': {'mobile': '98******10', 'name': 'Lakshmi Raman'},
            'children': fx.childrenResponse(twoChildren: true)['children'],
            'devices': [
              {
                'name': 'S-1',
                'device_name': 'Pixel 8',
                'platform': 'android',
                'app_version': '1.0.0',
                'last_active': '2026-12-03 19:40:00',
                'this_device': true,
              },
              {
                'name': 'S-2',
                'device_name': 'iPhone 13',
                'platform': 'ios',
                'app_version': '1.0.0',
                'last_active': '2026-11-28 08:10:00',
                'this_device': false,
              },
            ],
            'support_mobile': '9876543210',
          }),
    };

typedef Setup = ({String name, String locale, Brightness brightness, double textScale});

const setups = <Setup>[
  (name: 'en_light', locale: 'en', brightness: Brightness.light, textScale: 1.0),
  (name: 'en_dark', locale: 'en', brightness: Brightness.dark, textScale: 1.0),
  (name: 'ta_light_1.3x', locale: 'ta', brightness: Brightness.light, textScale: 1.3),
];

void main() {
  late Directory docs;
  setUp(() {
    docs = Directory.systemTemp.createTempSync('bb_tour');
    PathProviderPlatform.instance = FakePathProvider(docs);
  });
  tearDown(() => docs.deleteSync(recursive: true));

  for (final s in setups) {
    testWidgets('tour ${s.name}', (tester) async {
      if (tourDir != null) autoUpdateGoldenFiles = true;
      addTearDown(() => autoUpdateGoldenFiles = false);
      // Soft shadows as on a phone (the test default draws them as hard slabs).
      debugDisableShadows = false;
      tester.platformDispatcher
        ..platformBrightnessTestValue = s.brightness
        ..textScaleFactorTestValue = s.textScale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await pumpApp(
        tester,
        FakeApi(tourRoutes()),
        token: 'test-token-123',
        size: tourSize,
        prefs: {
          'selected_child': fx.studentA,
          'parent_name': 'Lakshmi',
          'asked_notification_permission': true,
          'locale': s.locale,
        },
      );
      await pumpUntil(tester, find.byType(AppNavBar));
      await settle(tester);

      final container = ProviderScope.containerOf(tester.element(find.byType(BBParentApp)));
      final router = container.read(routerProvider);

      Future<void> shot(String screen) async {
        await settle(tester);
        if (tourDir == null) return;
        await expectLater(
          find.byType(BBParentApp),
          matchesGoldenFile(Uri.file('$tourDir/${s.name}/$screen.png')),
        );
      }

      await shot('01_home');

      for (final tab in AcademicsTab.values) {
        container.read(academicsTabProvider.notifier).set(tab);
        router.go(Routes.academics);
        await shot('02_academics_${tab.name}');
      }

      unawaited(router.push('/test/SPT-1'));
      await shot('03_test_detail');
      router.pop();

      unawaited(router.push(Routes.rank));
      await shot('03b_rank_week');
      final toggle = tester.getRect(find.byType(SegmentedButton<RankPeriod>));
      await tester.tapAt(toggle.centerRight - const Offset(40, 0));
      await shot('03c_rank_month');
      router.pop();

      router.go(Routes.fees);
      await shot('04_fees');
      unawaited(router.push(Routes.receipts));
      await shot('05_receipts');
      router.pop();

      router.go(Routes.profile);
      await shot('06_profile');
      unawaited(router.push(Routes.settings));
      await shot('07_settings');
      router.pop();

      router.go(Routes.home);
      unawaited(router.push(Routes.history));
      await shot('08_reached_home_history');
      router.pop();

      expect(tester.takeException(), isNull);
      debugDisableShadows = true;
    });
  }

  testWidgets('tour login (signed out)', (tester) async {
    if (tourDir != null) autoUpdateGoldenFiles = true;
    addTearDown(() => autoUpdateGoldenFiles = false);
    await pumpApp(tester, FakeApi(tourRoutes()));
    await pumpUntil(tester, find.text('Sign in'));
    await settle(tester);
    if (tourDir != null) {
      await expectLater(find.byType(BBParentApp), matchesGoldenFile(Uri.file('$tourDir/login.png')));
    }
  });
}

/// Lets loads, route transitions and real I/O finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
  }
}
