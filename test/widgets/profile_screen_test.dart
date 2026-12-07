import 'dart:io';

import 'package:bb_academy_parent/app/app.dart';
import 'package:bb_academy_parent/app/router.dart';
import 'package:bb_academy_parent/core/utils/ist.dart';
import 'package:bb_academy_parent/design/components/app_nav_bar.dart';
import 'package:bb_academy_parent/features/profile/presentation/profile_animations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart' as fx;
import '../helpers/harness.dart';
import '../helpers/routes.dart';

Future<void> _openProfile(
  WidgetTester tester, {
  required DateTime clockUtc,
  Map<String, FakeResponse Function(dynamic)>? customRoutes,
  String locale = 'en',
  Size size = const Size(390, 844),
}) async {
  await pumpApp(
    tester,
    FakeApi(customRoutes ?? appRoutes()),
    token: 'test-token-123',
    size: size,
    prefs: {
      'selected_child': fx.studentA,
      'parent_name': 'Lakshmi',
      'asked_notification_permission': true,
      'locale': locale,
    },
  );
  // Set Ist.clock after pumpApp because pumpApp resets Ist.clock to testNow.
  final prevClock = Ist.clock;
  Ist.clock = () => clockUtc;
  addTearDown(() => Ist.clock = prevClock);

  await pumpUntil(tester, find.byType(AppNavBar));
  final container = ProviderScope.containerOf(tester.element(find.byType(BBParentApp)));
  container.read(routerProvider).go(Routes.profile);
  await pumpUntil(tester, find.byType(StudentPhotoHalo));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  late Directory docs;

  setUp(() {
    docs = Directory.systemTemp.createTempSync('bb_profile_test');
    PathProviderPlatform.instance = FakePathProvider(docs);
  });

  tearDown(() => docs.deleteSync(recursive: true));

  testWidgets('shows photo halo and birthday cake animations and omits Contacts on file', (tester) async {
    await _openProfile(
      tester,
      clockUtc: DateTime.utc(2026, 4, 29, 6, 30),
    );

    expect(find.byType(StudentPhotoHalo), findsOneWidget);
    expect(find.byType(BirthdayCakeAnimation), findsOneWidget);
    expect(find.text('12 years'), findsOneWidget);
    expect(find.text('Birthday in 2 days'), findsOneWidget);

    // Contacts on file must not be shown even though the API payload includes contacts.
    expect(find.text('Contacts on file'), findsNothing);
    expect(find.text('Lakshmi Raman'), findsNothing);
    expect(find.byIcon(Icons.call_rounded), findsNothing);

    // Tapping both animations triggers their interactive effects cleanly.
    await tester.tap(find.byType(StudentPhotoHalo));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.byType(BirthdayCakeAnimation));
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows Happy Birthday banner on the student birthday', (tester) async {
    // 2026-05-01 10:00 IST matches date_of_birth '2014-05-01' in appRoutes().
    await _openProfile(
      tester,
      clockUtc: DateTime.utc(2026, 5, 1, 4, 30),
    );

    expect(find.text('Happy Birthday!'), findsOneWidget);
    expect(find.text('Birthday today'), findsOneWidget);
    expect(find.byType(BirthdayCakeAnimation), findsOneWidget);
  });

  testWidgets('renders cleanly with reduced motion and in Tamil', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await _openProfile(
      tester,
      clockUtc: DateTime.utc(2026, 5, 1, 4, 30),
      locale: 'ta',
    );

    expect(find.byType(StudentPhotoHalo), findsOneWidget);
    expect(find.byType(BirthdayCakeAnimation), findsOneWidget);
    expect(find.text('பிறந்தநாள் வாழ்த்துக்கள்!'), findsOneWidget);
    expect(find.text('பதிவில் உள்ள தொடர்புகள்'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
