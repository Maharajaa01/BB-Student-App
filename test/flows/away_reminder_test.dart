import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_api.dart';
import '../helpers/harness.dart';
import '../helpers/routes.dart';

/// Every open is reported to activity.record_open; after a week away Home
/// shows the "check on your child" popup.
void main() {
  // The app has timers, so no pumpAndSettle: enough frames for the dialog to close.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  FakeApi apiWith(Map<String, Object?> openResponse) => FakeApi({
        ...appRoutes(),
        'activity.record_open': (_) => FakeResponse.json(openResponse),
      });

  testWidgets('a week away shows the popup, and it closes to Home', (tester) async {
    final api = apiWith({'recorded': true, 'days_away': 9, 'show_reminder': true});
    await pumpApp(tester, api, token: 'tok');

    await pumpUntil(tester, find.text('9 days away'));
    expect(find.text('You missed caring for Priya'), findsOneWidget);
    expect(api.callsTo('activity.record_open'), hasLength(1));
    expect(api.callsTo('activity.record_open').single.data, containsPair('platform', isNotEmpty));

    await tester.tap(find.text("See today's update"));
    await settle(tester);
    expect(find.text('9 days away'), findsNothing);
    await pumpUntil(tester, find.text('Has Priya reached home?'));
  });

  testWidgets('an everyday parent sees no popup', (tester) async {
    final api = apiWith({'recorded': true, 'days_away': 1, 'show_reminder': false});
    await pumpApp(tester, api, token: 'tok');

    await pumpUntil(tester, find.text('Has Priya reached home?'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(api.callsTo('activity.record_open'), hasLength(1));
    expect(find.textContaining('days away'), findsNothing);
  });

  testWidgets('an older server falls back to the last open on this phone', (tester) async {
    final api = FakeApi(appRoutes()); // no activity.record_open: 404
    final tenDaysAgo = DateTime.now().subtract(const Duration(days: 10));
    await pumpApp(tester, api, token: 'tok', prefs: {'last_opened_at': tenDaysAgo.millisecondsSinceEpoch});

    await pumpUntil(tester, find.text('10 days away'));
    await tester.tap(find.text('Later'));
    await settle(tester);
    expect(find.text('10 days away'), findsNothing);
  });
}
