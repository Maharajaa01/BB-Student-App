import 'dart:io';

import 'package:bb_academy_parent/core/api/interceptors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart' as fx;
import '../helpers/harness.dart';
import '../helpers/routes.dart';

/// Login -> Home -> Reached Home -> Fees -> download receipt, against a fake server.
/// The same flow runs on a device in integration_test/app_test.dart.
Future<FakeApi> runHappyPath(WidgetTester tester) async {
  final api = FakeApi(appRoutes());
  await pumpApp(tester, api);

  // Splash -> Login
  await pumpUntil(tester, find.text('Sign in'));
  await tester.enterText(find.byType(TextFormField).at(0), '+91 98765 43210');
  await tester.enterText(find.byType(TextFormField).at(1), 'Secret12');
  await tester.tap(find.text('Sign in'));

  // First sign-in explains the evening reminder before any system prompt.
  await pumpUntil(tester, find.text('Not now'));
  await tester.tap(find.text('Not now'));
  await tester.pump(const Duration(milliseconds: 600));

  // Home with the Reached Home card.
  await pumpUntil(tester, find.text('Has Priya reached home?'));
  await tester.tap(find.widgetWithText(FilledButton, 'Reached Home'));
  await pumpUntil(tester, find.text('Reached home at 07:52 PM'));
  expect(find.text('At home'), findsOneWidget);

  // Fees tab, then download the receipt.
  await tester.tap(find.text('Fees').last);
  await pumpUntil(tester, find.text('Monthly fee'));
  expect(find.text('Total paid'), findsNothing);
  await tester.scrollUntilVisible(
    find.byTooltip('Download receipt'),
    300,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byTooltip('Download receipt'));
  await pumpUntil(tester, find.text('Receipt downloaded'));
  return api;
}

void main() {
  late Directory docs;

  setUp(() {
    docs = Directory.systemTemp.createTempSync('bb_parent_test');
    PathProviderPlatform.instance = FakePathProvider(docs);
  });

  tearDown(() => docs.deleteSync(recursive: true));

  testWidgets('login, confirm Reached Home, download a receipt', (tester) async {
    final api = await runHappyPath(tester);

    // Login sent the normalised number and device info, without a token.
    final login = api.callsTo('auth.login').single;
    final body = login.data as Map<String, dynamic>;
    expect(body['mobile'], '9876543210');
    expect(body['device_id'], 'test-device');
    expect(body['app_version'], isNotEmpty);
    expect(login.headers[tokenHeader], isNull);

    // Every later call carries the token in X-Parent-Token, never Authorization.
    final dashboard = api.callsTo('home.get_dashboard').first;
    expect(dashboard.headers[tokenHeader], 'test-token-123');
    expect(dashboard.headers['Authorization'], isNull);

    // Confirm is a JSON POST with the phone's position.
    final confirm = api.callsTo('reached_home.confirm').single;
    expect(confirm.method, 'POST');
    expect((confirm.data as Map<String, dynamic>)['latitude'], 13.05);

    // The receipt PDF was saved under its receipt number.
    expect(File('${docs.path}/receipts/Receipt-FI-2026-00123.pdf').existsSync(), isTrue);
  });

  testWidgets('Reached Home is refused when the phone is away from the saved home', (tester) async {
    final routes = appRoutes();
    // About 10 km from FakeLocation.
    routes['home_location.get_home_location'] = (_) => const FakeResponse.json({
          'home': {'is_set': true, 'latitude': 13.10, 'longitude': 80.30},
          'siblings': <Object>[],
        });
    final api = FakeApi(routes);
    await pumpApp(tester, api, token: 'token', prefs: {'selected_child': fx.studentA});
    await pumpUntil(tester, find.text('Has Priya reached home?'));
    await tester.tap(find.widgetWithText(FilledButton, 'Reached Home'));
    await pumpUntil(tester, find.text('Not at home yet'));
    expect(find.textContaining("km from Priya's saved home location"), findsOneWidget);
    expect(api.callsTo('reached_home.confirm'), isEmpty);
  });

  testWidgets('Reached Home asks to set the home when the student has no location', (tester) async {
    final api = FakeApi(appRoutes(homeSet: false));
    await pumpApp(tester, api, token: 'token', prefs: {'selected_child': fx.studentA});
    await pumpUntil(tester, find.text('Has Priya reached home?'));
    await tester.tap(find.widgetWithText(FilledButton, 'Reached Home'));
    await pumpUntil(tester, find.text('Home location not set'));
    expect(api.callsTo('reached_home.confirm'), isEmpty);
    await tester.tap(find.text('Set home location'));
    await pumpUntil(tester, find.text('Use my current location'));
  });

  testWidgets('a 401 on any call signs the parent out to Login with the message', (tester) async {
    final routes = appRoutes();
    routes['home.get_children'] = (_) => const FakeResponse.json({
          'exception': 'frappe.exceptions.AuthenticationError: This account is disabled. Please contact the academy.',
          'exc_type': 'AuthenticationError',
        }, status: 401);
    routes['home.get_dashboard'] = routes['home.get_children']!;
    final api = FakeApi(routes);
    await pumpApp(tester, api, token: 'old-token', prefs: {'selected_child': 'BB-2026-0299'});
    await pumpUntil(tester, find.text('Sign in'));
    expect(find.text('This account is disabled. Please contact the academy.'), findsOneWidget);
  });

  testWidgets('wrong password shows the server message and stays on Login', (tester) async {
    final routes = appRoutes();
    routes['auth.login'] = (_) => const FakeResponse.json({
          'exc_type': 'AuthenticationError',
          '_server_messages': '["{\\"message\\": \\"Mobile number or password is incorrect.\\"}"]',
        }, status: 401);
    await pumpApp(tester, FakeApi(routes));
    await pumpUntil(tester, find.text('Sign in'));
    await tester.enterText(find.byType(TextFormField).at(0), '9876543210');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong');
    await tester.tap(find.text('Sign in'));
    await pumpUntil(tester, find.text('Mobile number or password is incorrect.'));
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('must_change_password forces the Change Password screen', (tester) async {
    final routes = appRoutes();
    routes['auth.login'] = (_) => FakeResponse.json(fx.loginResponse(mustChange: 1));
    await pumpApp(tester, FakeApi(routes));
    await pumpUntil(tester, find.text('Sign in'));
    await tester.enterText(find.byType(TextFormField).at(0), '9876543210');
    await tester.enterText(find.byType(TextFormField).at(1), 'Office12');
    await tester.tap(find.text('Sign in'));
    await pumpUntil(tester, find.text('Set your password'));
    expect(find.text('Save password'), findsOneWidget);
  });
}
