import 'dart:io';

import 'package:bb_academy_parent/features/reached_home/presentation/voice_note_sheet.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart' as fx;
import '../helpers/harness.dart';
import '../helpers/routes.dart';

/// Writes a small file instead of using the microphone.
class FakeRecorder implements VoiceRecorder {
  FakeRecorder({this.length = const Duration(seconds: 8)});

  final Duration length;
  String? _path;
  int starts = 0;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<void> start(String path) async {
    starts++;
    _path = path;
    File(path).writeAsBytesSync(List.filled(64, 7));
  }

  @override
  Future<VoiceNote?> stop() async => _path == null ? null : VoiceNote(_path!, length);

  @override
  Stream<double> levels() => const Stream.empty();

  @override
  Future<void> dispose() async {}
}

/// About 10 km from FakeLocation, so the geofence says "not at home".
Map<String, FakeResponse Function(RequestOptions)> awayRoutes() {
  final routes = appRoutes();
  routes['home_location.get_home_location'] = (_) => const FakeResponse.json({
    'home': {'is_set': true, 'latitude': 13.10, 'longitude': 80.30},
    'siblings': <Object>[],
  });
  routes['reached_home.confirm_with_voice'] = (_) => FakeResponse.json({
    'student': {'name': fx.studentA},
    'reached_home': {...fx.reachedHomeState('confirmed'), 'location_check': 'Voice note'},
  });
  return routes;
}

Future<void> openVoiceSheet(WidgetTester tester) async {
  await pumpUntil(tester, find.text('Has Priya reached home?'));
  await tester.tap(find.widgetWithText(FilledButton, 'Reached Home'));
  await pumpUntil(tester, find.text('Not at home yet'));
  await tester.tap(find.text('Record voice note'));
  await pumpUntil(tester, find.text('Not at home?'));
}

Future<void> recordNote(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('voice-mic')));
  await pumpUntil(tester, find.text('Tap to stop'));
  await tester.tap(find.byKey(const ValueKey('voice-mic')));
  await pumpUntil(tester, find.byKey(const ValueKey('voice-preview')));
}

void main() {
  late Directory docs;

  setUp(() {
    docs = Directory.systemTemp.createTempSync('bb_parent_voice');
    PathProviderPlatform.instance = FakePathProvider(docs);
  });

  tearDown(() => docs.deleteSync(recursive: true));

  testWidgets('away from home: a voice note confirms Reached Home', (tester) async {
    final api = FakeApi(awayRoutes());
    final recorder = FakeRecorder();
    await pumpApp(
      tester,
      api,
      token: 'token',
      prefs: {'selected_child': fx.studentA},
      overrides: [voiceRecorderProvider.overrideWithValue(() => recorder)],
    );
    await openVoiceSheet(tester);
    await recordNote(tester);

    await tester.tap(find.byKey(const ValueKey('voice-send')));
    await pumpUntil(tester, find.text('Voice note sent. Priya is marked as reached home.'));

    // One multipart upload: the note plus the student, length and position.
    expect(api.callsTo('reached_home.confirm'), isEmpty);
    final call = api.callsTo('reached_home.confirm_with_voice').single;
    expect(call.method, 'POST');
    final form = call.data as FormData;
    final fields = Map.fromEntries(form.fields);
    expect(fields['student'], fx.studentA);
    expect(fields['duration'], '8');
    expect(fields['latitude'], '13.05');
    expect(form.files.single.key, 'voice_note');
    expect(form.files.single.value.filename, 'voice_note.m4a');

    // The card is confirmed and says how.
    expect(find.text('Voice note'), findsOneWidget);
    // The temporary recording is cleaned up.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    expect(docs.listSync().whereType<File>().where((f) => f.path.endsWith('.m4a')), isEmpty);
  });

  testWidgets('a failed upload keeps the recording so the parent can retry', (tester) async {
    final routes = awayRoutes();
    var fail = true;
    final ok = routes['reached_home.confirm_with_voice']!;
    routes['reached_home.confirm_with_voice'] = (r) => fail
        ? const FakeResponse.json({
            'exc_type': 'ValidationError',
            '_server_messages': '["{\\"message\\": \\"The voice note is empty. Please record it again.\\"}"]',
          }, status: 417)
        : ok(r);
    final api = FakeApi(routes);
    final recorder = FakeRecorder();
    await pumpApp(
      tester,
      api,
      token: 'token',
      prefs: {'selected_child': fx.studentA},
      overrides: [voiceRecorderProvider.overrideWithValue(() => recorder)],
    );
    await openVoiceSheet(tester);
    await recordNote(tester);

    await tester.tap(find.byKey(const ValueKey('voice-send')));
    await pumpUntil(tester, find.byKey(const ValueKey('voice-error')));
    expect(find.text('The voice note is empty. Please record it again.'), findsOneWidget);
    expect(find.byKey(const ValueKey('voice-preview')), findsOneWidget);

    fail = false;
    await tester.tap(find.byKey(const ValueKey('voice-send')));
    await pumpUntil(tester, find.text('Voice note sent. Priya is marked as reached home.'));
    expect(recorder.starts, 1);
    expect(api.callsTo('reached_home.confirm_with_voice'), hasLength(2));
  });

  testWidgets('a very short recording is refused before upload', (tester) async {
    final api = FakeApi(awayRoutes());
    await pumpApp(
      tester,
      api,
      token: 'token',
      prefs: {'selected_child': fx.studentA},
      overrides: [
        voiceRecorderProvider.overrideWithValue(() => FakeRecorder(length: const Duration(milliseconds: 600))),
      ],
    );
    await openVoiceSheet(tester);
    await tester.tap(find.byKey(const ValueKey('voice-mic')));
    await pumpUntil(tester, find.text('Tap to stop'));
    await tester.tap(find.byKey(const ValueKey('voice-mic')));
    await pumpUntil(tester, find.textContaining('That was too short'));
    expect(find.byKey(const ValueKey('voice-send')), findsNothing);
    expect(api.callsTo('reached_home.confirm_with_voice'), isEmpty);
  });

  testWidgets('home not mapped also offers a voice note', (tester) async {
    final routes = appRoutes(homeSet: false);
    routes['reached_home.confirm_with_voice'] = awayRoutes()['reached_home.confirm_with_voice']!;
    final api = FakeApi(routes);
    await pumpApp(
      tester,
      api,
      token: 'token',
      prefs: {'selected_child': fx.studentA},
      overrides: [voiceRecorderProvider.overrideWithValue(FakeRecorder.new)],
    );
    await pumpUntil(tester, find.text('Has Priya reached home?'));
    await tester.tap(find.widgetWithText(FilledButton, 'Reached Home'));
    await pumpUntil(tester, find.text('Home location not set'));
    await tester.tap(find.text('Record voice note'));
    await pumpUntil(tester, find.text('Not at home?'));
    await recordNote(tester);
    await tester.tap(find.byKey(const ValueKey('voice-send')));
    await pumpUntil(tester, find.text('Voice note sent. Priya is marked as reached home.'));
    // No position when the home isn't mapped.
    final form = api.callsTo('reached_home.confirm_with_voice').single.data as FormData;
    expect(Map.fromEntries(form.fields).containsKey('latitude'), isFalse);
  });
}
