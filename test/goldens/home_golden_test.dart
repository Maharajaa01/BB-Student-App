import 'dart:ui';

import 'package:bb_academy_parent/app/app.dart';
import 'package:flutter/rendering.dart' show debugDisableShadows;
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart' as fx;
import '../helpers/harness.dart';
import '../helpers/routes.dart';

/// Home for a signed-in parent at 360 px wide, light and dark, one and two children.
/// Regenerate with: flutter test --update-goldens test/goldens
void main() {
  for (final twoChildren in [false, true]) {
    for (final brightness in Brightness.values) {
      final name = 'home_${twoChildren ? 2 : 1}_child_${brightness.name}';
      testWidgets(name, (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        // Soft shadows as on a phone (the test default draws them as hard slabs).
        debugDisableShadows = false;

        await pumpApp(
          tester,
          FakeApi(appRoutes(twoChildren: twoChildren)),
          token: 'test-token-123',
          size: const Size(360, 900),
          prefs: {
            'selected_child': fx.studentA,
            'parent_name': 'Lakshmi',
            'asked_notification_permission': true,
            'locale': 'en',
          },
        );
        await pumpUntil(tester, find.text('Has Priya reached home?'));
        if (twoChildren) expect(find.text('Arjun'), findsOneWidget);

        await expectLater(find.byType(BBParentApp), matchesGoldenFile('goldens/$name.png'));
        debugDisableShadows = true;
      });
    }
  }
}
