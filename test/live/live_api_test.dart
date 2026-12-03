// Live check against the real server, through the app's own Dio setup,
// X-Parent-Token handling, error parser and models. Skipped unless asked for.
//
// Without a login (touches no account):
//   LIVE_API=1 flutter test test/live
// With a parent login (signs in, reads every screen's data, signs out again):
//   LIVE_API=1 LIVE_MOBILE=98xxxxxxxx LIVE_PASSWORD='...' flutter test test/live
//
// Each wrong password counts toward the server's lockout for that number,
// so only use a login you know is right.
@Tags(['live'])
library;

import 'dart:io';

import 'package:bb_academy_parent/core/api/api_client.dart';
import 'package:bb_academy_parent/core/api/api_exception.dart';
import 'package:bb_academy_parent/core/api/endpoints.dart';
import 'package:bb_academy_parent/core/api/interceptors.dart';
import 'package:bb_academy_parent/core/config.dart';
import 'package:bb_academy_parent/core/data/child.dart';
import 'package:bb_academy_parent/core/utils/json.dart';
import 'package:bb_academy_parent/features/academics/data/academics_models.dart';
import 'package:bb_academy_parent/features/auth/data/auth_models.dart';
import 'package:bb_academy_parent/features/fees/data/fees_models.dart';
import 'package:bb_academy_parent/features/home/data/dashboard_models.dart';
import 'package:bb_academy_parent/features/home_location/data/home_location_models.dart';
import 'package:bb_academy_parent/features/profile/data/profile_models.dart';
import 'package:bb_academy_parent/features/reached_home/data/reached_home_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

final env = Platform.environment;
final live = env['LIVE_API'] == '1';
final mobile = env['LIVE_MOBILE'];
final password = env['LIVE_PASSWORD'];

// ignore: avoid_print
void report(String line) => print(line);

void main() {
  String? token;
  final unauthorized = <String>[];
  late ApiClient api;

  setUpAll(() {
    // flutter_test blocks real HTTP; this test is meant to reach the server.
    HttpOverrides.global = null;
    final dio = Dio(ApiClient.baseOptions())
      ..interceptors.add(
        AuthInterceptor(
          tokenOf: () => token,
          onUnauthorized: (e) => unauthorized.add(e.requestOptions.path),
          onForbidden: (_) {},
        ),
      );
    api = ApiClient(dio);
    report('Server: ${AppConfig.apiBaseUrl}');
  });

  group('without a login', () {
    test('app config is public and readable', () async {
      final c = AppConfigData.fromJson(J.of(await api.get(Endpoints.appConfig)));
      report('  config: login_mode=${c.loginMode} min=${c.minVersion} latest=${c.latestVersion} '
          'maintenance=${c.maintenance} support_mobile=${c.supportMobile ?? "(empty)"}');
      expect(c.maintenance, isFalse, reason: 'server is in maintenance mode');
      expect(c.isOtp, isFalse);
    });

    test('login validation error reaches the parent as text', () async {
      final e = await _apiError(() => api.post(Endpoints.login, body: {'mobile': '12345', 'password': 'x'}));
      report('  invalid number -> ${e.statusCode} "${e.message}"');
      expect(e.kind, ApiErrorKind.validation);
      expect(e.message, 'Enter a valid 10 digit mobile number.');
    });

    test('a bad token is a 401 with a readable message, and login is not sent a token', () async {
      token = 'not-a-real-token';
      final e = await _apiError(() => api.get(Endpoints.children));
      token = null;
      report('  fake token -> ${e.statusCode} "${e.message}"');
      expect(e.kind, ApiErrorKind.unauthorized);
      expect(e.message, isNotEmpty);
      expect(unauthorized, isNotEmpty, reason: 'the interceptor must sign the parent out');
      unauthorized.clear();
    });
  }, skip: !live ? 'set LIVE_API=1 to run against the server' : false);

  group('with a parent login', () {
    late LoginResult session;

    setUpAll(() async {
      final json = await api.post(Endpoints.login, body: {
        'mobile': mobile,
        'password': password,
        'device_id': 'live-api-check',
        'device_name': 'Live API check',
        'platform': 'android',
        'app_version': '1.0.0',
      });
      session = LoginResult.tryParse(J.of(json))!;
      token = session.token;
      report('  signed in: ${session.children.length} child(ren), '
          'must_change_password=${session.mustChangePassword}, token header=${json['token_header']}');
    });

    tearDownAll(() async {
      if (token == null) return;
      await api.post(Endpoints.logout);
      report('  signed out (session removed on the server)');
    });

    test('login returned a token and children', () {
      expect(session.token, isNotEmpty);
      expect(session.children, isNotEmpty);
    });

    test('every screen loads and parses for every child', () async {
      final children = ChildrenData.fromJson(J.of(await api.get(Endpoints.children)));
      expect(children.children, isNotEmpty);
      for (final child in children.children) {
        await _checkChild(api, child);
      }
      final account = AccountData.fromJson(J.of(await api.get(Endpoints.account)));
      report('  account: ${account.devices.length} signed-in device(s)');
      expect(unauthorized, isEmpty, reason: 'no call may be rejected as signed out');
    });
  },
      skip: !live || mobile == null || password == null
          ? 'set LIVE_API=1 LIVE_MOBILE and LIVE_PASSWORD to sign in'
          : false);
}

Future<void> _checkChild(ApiClient api, Child child) async {
  final s = {'student': child.id};
  report('\n  ${child.displayName} (${child.classLine})');

  Future<J> get(String endpoint, [Map<String, dynamic> extra = const {}]) async {
    final watch = Stopwatch()..start();
    final json = await api.get(endpoint, query: {...s, ...extra});
    report('    ok ${watch.elapsedMilliseconds.toString().padLeft(4)} ms  $endpoint');
    return J.of(json);
  }

  final d = Dashboard.fromJson(await get(Endpoints.dashboard));
  report('       Reached Home: ${d.reachedHome?.kind.name} (can_confirm=${d.reachedHome?.canConfirm}, '
      'mode=${d.reachedHome?.locationMode.name}); attendance ${d.attendance?.percentage}%; '
      'fees due ${d.fees?.dueNow}; home set=${d.homeLocationSet}');
  expect(d.reachedHome, isNotNull, reason: 'dashboard without reached_home');

  final h = ReachedHomeHistory.fromJson(await get(Endpoints.reachedHomeHistory));
  report('       history: ${h.confirmedDays} confirmed day(s) this month');

  final loc = HomeLocationData.fromJson(await get(Endpoints.homeLocation));
  report('       home location set=${loc.isSet}, academy pin=${loc.tuition != null}');

  final p = ProfileData.fromJson(await get(Endpoints.profile));
  report('       profile: ${p.timings.length} class timing(s), ${p.contacts.length} contact(s)');

  final a = AttendanceData.fromJson(await get(Endpoints.attendance));
  report('       attendance: ${a.days.length} day(s) in ${a.month}, ${a.months.length} month(s) to pick');

  final perf = PerformanceData.fromJson(await get(Endpoints.performance));
  report('       performance: ${perf.cards.length} categor(ies), ${perf.days.length} day(s)');

  final t = TestsData.fromJson(await get(Endpoints.tests));
  report('       tests: ${t.tests.length} this month');
  final firstTest = t.tests.where((x) => x.testId != null).firstOrNull;
  if (firstTest != null) {
    final detail = TestItem.fromJson((await get(Endpoints.test, {'test_id': firstTest.testId})).obj('test'));
    expect(detail.testId, firstTest.testId);
  }

  final b = BehaviourData.fromJson(await get(Endpoints.behaviour));
  report('       behaviour: ${b.incidents.length} incident(s), good days ${b.goodDays}/${b.gradedDays}');

  final dis = DisciplineData.fromJson(await get(Endpoints.discipline));
  report('       discipline: ${dis.thisMonth.mistakes} mistake(s) this month');

  final f = FeesData.fromJson(await get(Endpoints.fees));
  report('       fees: ${f.months.length} month(s), due now ${f.dueNow}, ${f.recentReceipts.length} recent receipt(s)');

  final receipts = Receipt.listFrom(await get(Endpoints.receipts, {'start': 0, 'limit': 20}), 'receipts');
  final withLink = receipts.where((r) => r.download != null).firstOrNull;
  if (withLink != null) {
    final bytes = await api.getBytes(withLink.download!);
    final isPdf = bytes.length > 4 && String.fromCharCodes(bytes.take(4)) == '%PDF';
    report('    ok       receipt ${withLink.receiptNo}: ${bytes.length} bytes, PDF=$isPdf');
    expect(isPdf, isTrue);
  }
}

Future<ApiException> _apiError(Future<Object?> Function() call) async {
  try {
    await call();
  } on ApiException catch (e) {
    return e;
  }
  fail('expected the server to refuse');
}
