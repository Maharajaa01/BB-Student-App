import 'package:bb_academy_parent/core/api/interceptors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/harness.dart';
import '../helpers/routes.dart';

Map<String, Object?> _board({Map<String, Object?>? session, bool withConfirmation = false}) => {
      'date': '2026-12-03',
      'is_today': true,
      'standard': '10TH',
      'batch': 'II',
      'class_session': session,
      'summary': {
        'total': 3,
        'reached': withConfirmation ? 1 : 0,
        'waiting': withConfirmation ? 1 : 0,
        'not_yet': withConfirmation ? 0 : 2,
        'absent': 1,
        'without_app': 1,
        'average_minutes': withConfirmation ? 22 : null,
      },
      'students': [
        {
          'student': 'BB-1',
          'student_name': 'Priya S',
          'state': withConfirmation ? 'confirmed' : 'not_yet',
          'attendance_status': 'Present',
          if (withConfirmation) ...{
            'confirmed_at': '2026-12-03 19:52:10',
            'minutes_after_end': 22,
            'confirmed_by_relation': 'Mother',
            'location_check': 'At home',
          },
          'has_app': true,
          'contact': '9876543210',
        },
        {
          'student': 'BB-2',
          'student_name': 'Arun K',
          'state': withConfirmation ? 'pending' : 'not_yet',
          'attendance_status': 'Present',
          'has_app': false,
          'contact': '9876500000',
        },
        {
          'student': 'BB-3',
          'student_name': 'Divya R',
          'state': 'not_applicable',
          'attendance_status': 'Absent',
          'message': 'Marked absent today.',
          'has_app': true,
        },
      ],
    };

const _started = {'status': 'Started', 'started_at': '2026-12-03 17:30:00', 'started_by': 'Staff One'};
const _ended = {
  'status': 'Ended',
  'started_at': '2026-12-03 17:30:00',
  'ended_at': '2026-12-03 19:30:00',
  'ended_by': 'Staff One',
  'duration_minutes': 120,
};

void main() {
  testWidgets('staff sign in, start and end a class, then see who reached home', (tester) async {
    var stage = 'none';
    final routes = appRoutes()
      ..['staff.login'] = ((_) => const FakeResponse.json({
            'token': 'staff-token-1',
            'role': 'staff',
            'staff': {'user': 'staff@example.com', 'full_name': 'Staff One'},
          }))
      ..['staff.get_options'] = ((_) => const FakeResponse.json({
            'staff': {'full_name': 'Staff One'},
            'standards': ['9TH', '10TH'],
            'batches': ['I', 'II'],
            'sessions': <Object>[],
          }))
      ..['staff.get_board'] = ((_) => FakeResponse.json(switch (stage) {
            'started' => _board(session: _started),
            'ended' => _board(session: _ended, withConfirmation: true),
            _ => _board(),
          }))
      ..['staff.start_class'] = ((_) {
        stage = 'started';
        return FakeResponse.json(_board(session: _started));
      })
      ..['staff.end_class'] = ((_) {
        stage = 'ended';
        return FakeResponse.json(_board(session: _ended, withConfirmation: true));
      });
    final api = FakeApi(routes);
    await pumpApp(tester, api);

    // Login, switched to Staff.
    await pumpUntil(tester, find.text('Sign in'));
    await tester.tap(find.text('Staff'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextFormField).at(0), 'staff@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'Secret12');
    await tester.tap(find.text('Sign in'));

    // Staff board: choose the class.
    await pumpUntil(tester, find.text('Choose a standard and batch to start.'));
    expect(find.text('Hello, Staff'), findsOneWidget);
    await tester.tap(find.text('Standard'));
    await pumpUntil(tester, find.text('10TH').last);
    await tester.tap(find.text('10TH').last);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Batch'));
    await pumpUntil(tester, find.text('II').last);
    await tester.tap(find.text('II').last);

    // Not started -> Class Started.
    await pumpUntil(tester, find.text('Class not started'));
    expect(find.text('Waiting for class to end'), findsNWidgets(2));
    await tester.tap(find.widgetWithText(FilledButton, 'Class Started'));
    await pumpUntil(tester, find.text('Class is going on'));
    expect(find.textContaining('Started at 5:30 PM'), findsOneWidget);

    // Class Ended asks first, then opens Reached Home for parents.
    await tester.tap(find.widgetWithText(FilledButton, 'Class Ended'));
    await pumpUntil(tester, find.text('End the class?'));
    await tester.tap(find.text('Class Ended').last);
    await pumpUntil(tester, find.text('Class ended at 7:30 PM'));
    expect(find.text('Reached at 7:52 PM · took 22 min'), findsOneWidget);
    expect(find.text('by Mother'), findsOneWidget);
    expect(find.text('Not reached yet'), findsOneWidget);
    expect(find.text('No app'), findsOneWidget);
    expect(find.text('Absent'), findsWidgets);

    // Staff calls carry X-Staff-Token, never the parent header; login none.
    expect(api.callsTo('staff.login').single.headers[staffTokenHeader], isNull);
    final end = api.callsTo('staff.end_class').single;
    expect(end.headers[staffTokenHeader], 'staff-token-1');
    expect(end.headers[tokenHeader], isNull);
    expect(end.data, {'standard': '10TH', 'batch': 'II'});
    // No parent data was loaded.
    expect(api.callsTo('home.get_children'), isEmpty);
  });

  testWidgets('a signed-in staff phone opens straight on the board', (tester) async {
    final routes = appRoutes()
      ..['staff.get_options'] = ((_) => const FakeResponse.json({
            'standards': ['10TH'],
            'batches': ['II'],
          }))
      ..['staff.get_board'] = ((_) => FakeResponse.json(_board(session: _ended, withConfirmation: true)));
    final api = FakeApi(routes);
    await pumpApp(
      tester,
      api,
      token: 'staff-token-1',
      prefs: {'session_role': 'staff', 'staff_standard': '10TH', 'staff_batch': 'II'},
    );
    await pumpUntil(tester, find.text('Class ended at 7:30 PM'));
    expect(api.callsTo('home.get_dashboard'), isEmpty);
  });
}
