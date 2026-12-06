import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../helpers/fake_api.dart';
import '../helpers/harness.dart';
import '../helpers/routes.dart';

void main() {
  late Directory docs;

  setUp(() {
    docs = Directory.systemTemp.createTempSync('bb_login_test');
    PathProviderPlatform.instance = FakePathProvider(docs);
  });

  tearDown(() => docs.deleteSync(recursive: true));

  testWidgets('floating icons switch hero scenes interactively', (tester) async {
    await pumpApp(tester, FakeApi(appRoutes()));
    await pumpUntil(tester, find.text('Sign in'));

    // Starts on the Family scene.
    expect(find.text('Together with BB Academy'), findsOneWidget);

    // Tapping the study floating icon switches to Tests, Marks & Progress.
    await tester.tap(find.byIcon(Icons.menu_book_rounded));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tests, Marks & Progress'), findsOneWidget);

    // Tapping the safety floating icon switches to Evening Reached Home.
    await tester.tap(find.byIcon(Icons.home_rounded));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Evening Reached Home'), findsOneWidget);
  });

  testWidgets('mobile field shows live digit count and check badge when valid', (tester) async {
    await pumpApp(tester, FakeApi(appRoutes()));
    await pumpUntil(tester, find.text('Sign in'));

    final mobileField = find.byType(TextFormField).at(0);
    await tester.enterText(mobileField, '98765');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('5/10'), findsOneWidget);

    await tester.enterText(mobileField, '9876543210');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'Secret12');
    await tester.pump(const Duration(milliseconds: 300));
    // Welcome Box header badge + footer both show verified_user_rounded once form is ready.
    expect(find.byIcon(Icons.verified_user_rounded), findsAtLeastNWidgets(2));
  });

  testWidgets('renders cleanly with reduced motion enabled', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await pumpApp(tester, FakeApi(appRoutes()));
    await pumpUntil(tester, find.text('Sign in'));

    expect(find.text('BB Academy'), findsOneWidget);
    expect(find.text('Together with BB Academy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
