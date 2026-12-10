import 'package:bb_academy_parent/core/data/child.dart';
import 'package:bb_academy_parent/core/utils/json.dart';
import 'package:bb_academy_parent/features/academics/data/academics_models.dart';
import 'package:bb_academy_parent/features/auth/data/auth_models.dart';
import 'package:bb_academy_parent/features/fees/data/fees_models.dart';
import 'package:bb_academy_parent/features/home/data/dashboard_models.dart';
import 'package:bb_academy_parent/features/home_location/data/home_location_models.dart';
import 'package:bb_academy_parent/features/profile/data/profile_models.dart';
import 'package:bb_academy_parent/features/reached_home/data/reached_home_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart' as fx;

/// Every parser must accept a full payload, an empty one, and one with every
/// field of the wrong type, without throwing.
final parsers = <String, Object? Function(J)>{
  'AppConfigData': AppConfigData.fromJson,
  'LoginResult': LoginResult.tryParse,
  'AccountData': AccountData.fromJson,
  'Child': Child.tryParse,
  'ChildrenData': ChildrenData.fromJson,
  'Dashboard': Dashboard.fromJson,
  'ReachedHomeState': ReachedHomeState.fromJson,
  'ReachedHomeHistory': ReachedHomeHistory.fromJson,
  'HomeLocationData': HomeLocationData.fromJson,
  'ProfileData': ProfileData.fromJson,
  'AttendanceData': AttendanceData.fromJson,
  'PerformanceData': PerformanceData.fromJson,
  'TestsData': TestsData.fromJson,
  'TestItem': TestItem.fromJson,
  'BehaviourData': BehaviourData.fromJson,
  'DisciplineData': DisciplineData.fromJson,
  'FeesData': FeesData.fromJson,
  'Receipt': Receipt.tryParse,
};

/// The same keys with nonsense types.
const garbage = J({
  'student': 42,
  'student_name': ['x'],
  'children': 'not a list',
  'summary': 'nope',
  'cards': [1, 2],
  'reached_home': 7,
  'months': {'a': 1},
  'days': [null, 1, 'x', {'date': 99}],
  'home': 'x',
  'tests': [{'marks_obtained': 'abc', 'subjects': 'Maths'}],
  'token': 123,
  'state': ['pending'],
  'date': 20261203,
  'thresholds': null,
  'this_month': 'x',
  'receipt_no': {'a': 1},
});

const attendance = {
  'student': {'student': 'BB-2026-0299'},
  'month': '2026-11',
  'months': ['2026-12', '2026-11'],
  'summary': {
    'working_days': 20,
    'attended': 19,
    'present': 17,
    'absent': 1,
    'late': 2,
    'early_outs': 0,
    'percentage': 95.0,
    'band': {'key': 'excellent', 'label': 'Excellent Attendance'},
    'current_streak': 6,
    'best_streak': 11,
  },
  'days': [
    {'date': '2026-11-03', 'status': 'Present', 'style': 'success', 'remarks': '', 'early_out_time': null, 'early_out_reason': null},
    {'date': '2026-11-04', 'status': 'Early Outs', 'style': 'info', 'remarks': 'Fever', 'early_out_time': '18:40', 'early_out_reason': 'Fever'},
  ],
  'trend': [
    {'month': '2026-10', 'marked': 22, 'attended': 20},
    {'month': '2026-11', 'marked': 20, 'attended': 19, 'percentage': 95.0},
  ],
};

const discipline = {
  'thresholds': {'call': 3, 'meeting': 5, 'review': 10},
  'this_month': {'month': '2026-12', 'mistakes': 0, 'style': 'success', 'message': null, 'follow_up': <Object>[]},
  'months': [
    {
      'month': '2026-11',
      'label': 'November 2026',
      'mistakes': 4,
      'breakdown': {'test': 2, 'study': 1, 'behaviour': 1},
      'style': 'info',
      'message': 'The academy will call you about this month\'s mistakes.',
      'closed': false,
      'follow_up': [
        {'step': 'Call', 'done': true, 'on': '2026-11-20'},
      ],
      'last_mistake_on': '2026-11-19',
    },
  ],
  'late_permissions': [
    {'date': '2026-11-10', 'time': '18:20', 'late_reason': 'School event'},
  ],
  'discipline_permissions': <Object>[],
};

void main() {
  group('every model survives empty and wrong-typed payloads', () {
    for (final entry in parsers.entries) {
      test(entry.key, () {
        expect(() => entry.value(const J({})), returnsNormally);
        expect(() => entry.value(garbage), returnsNormally);
      });
    }
  });

  test('login', () {
    final r = LoginResult.tryParse(J(fx.loginResponse(twoChildren: true, mustChange: 1)))!;
    expect(r.token, 'test-token-123');
    expect(r.mustChangePassword, isTrue);
    expect(r.parent.name, 'Lakshmi');
    expect(r.children.map((c) => c.id), [fx.studentA, fx.studentB]);
    expect(LoginResult.tryParse(const J({})), isNull);
  });

  test('app config', () {
    final c = AppConfigData.fromJson(J(fx.appConfig));
    expect(c.maintenance, isFalse);
    expect(c.isOtp, isFalse);
    expect(c.supportMobile, '9876543210');
    expect(AppConfigData.fromJson(const J({'maintenance': '1', 'login_mode': 'otp'})).maintenance, isTrue);
  });

  test('dashboard', () {
    final d = Dashboard.fromJson(J(fx.dashboard(fx.studentA)));
    expect(d.student?.firstName, 'Priya');
    expect(d.reachedHome?.kind, ReachedHomeKind.pending);
    expect(d.reachedHome?.canConfirm, isTrue);
    expect(d.attendance?.percentage, 92.5);
    expect(d.attendance?.band?.key, 'excellent');
    expect(d.latestTest?.marks, '18/20');
    expect(d.fees?.dueNow, 3000);
    expect(d.fees?.overdueMonths, 1);
    expect(d.fees?.nextDue?.dueDate, DateTime(2027, 1, 5));
    expect(d.discipline.needsAttention, isTrue);

    final minimal = Dashboard.fromJson(const J({}));
    expect(minimal.reachedHome, isNull);
    expect(minimal.latestTest, isNull);
    expect(minimal.homeLocationSet, isTrue, reason: 'unknown must not nag the parent');
    expect(minimal.parentMeetings, isEmpty, reason: 'older servers send no parent_meetings');
  });

  test('dashboard parent meetings', () {
    final d = Dashboard.fromJson(const J({
      'parent_meetings': [
        {
          'kind': 'mistakes',
          'month': '2026-11',
          'categories': [
            {'category': 'test', 'count': '8'},
            {'category': 'behaviour', 'count': 5},
          ],
          'count': 8,
          'informed': 1,
          'informed_on': '2026-11-20 10:15:00',
        },
        {'kind': 'attendance', 'month': '2026-12', 'categories': [], 'count': 5, 'informed': false},
        {'kind': 'something-new', 'count': 3},
      ],
    }));
    expect(d.parentMeetings, hasLength(2), reason: 'unknown kinds are skipped');
    final m = d.parentMeetings.first;
    expect(m.kind, ParentMeetingKind.mistakes);
    expect(m.categories.map((c) => '${c.category}:${c.count}'), ['test:8', 'behaviour:5']);
    expect(m.informed, isTrue);
    expect(m.informedOn, isNotNull);
    expect(d.parentMeetings.last.kind, ParentMeetingKind.attendance);
    expect(d.parentMeetings.last.informed, isFalse);
  });

  test('reached home state', () {
    final s = ReachedHomeState.fromJson(J(fx.reachedHomeState('confirmed')));
    expect(s.kind, ReachedHomeKind.confirmed);
    expect(s.confirmedAt, DateTime.utc(2026, 12, 3, 14, 22, 10, 123, 456));
    expect(s.locationCheck, 'At home');
    expect(s.tuitionEndTime.toString(), '19:30');
    expect(ReachedHomeState.fromJson(const J({'state': 'weird'})).kind, ReachedHomeKind.unknown);
    // can_confirm missing: pending implies it.
    expect(ReachedHomeState.fromJson(const J({'state': 'pending'})).canConfirm, isTrue);
    expect(LocationMode.parse('required'), LocationMode.required);
    expect(LocationMode.parse(null), LocationMode.record);
  });

  test('attendance', () {
    final a = AttendanceData.fromJson(const J(attendance));
    expect(a.percentage, 95.0);
    expect(a.days[1].earlyOutTime.toString(), '18:40');
    expect(a.trend.first.percentage, closeTo(90.9, 0.1), reason: 'derived from marked/attended');
    expect(a.months.first, '2026-12');
  });

  test('discipline: minimal this_month and past months', () {
    final d = DisciplineData.fromJson(const J(discipline));
    expect(d.thisMonth.mistakes, 0);
    expect(d.thisMonth.hasBreakdown, isFalse);
    expect(d.pastMonths.single.followUp.single.done, isTrue);
    expect(d.latePermissions.single.time.toString(), '18:20');
    final empty = DisciplineData.fromJson(const J({}));
    expect(empty.call, 3);
    expect(empty.review, 10);
  });

  test('fees', () {
    final f = FeesData.fromJson(J(fx.fees));
    expect(f.dueNow, 3000);
    expect(f.dueDay, 5);
    expect(f.scholarship, isFalse);
    expect(f.months.map((m) => m.group), [FeeGroup.paid, FeeGroup.due]);
    expect(f.recentReceipts.single.fileName, 'Receipt-FI-2026-00123.pdf');
    expect(const Receipt(receiptNo: 'A/B 1').fileName, 'Receipt-A-B-1.pdf');
  });

  test('tests', () {
    final t = TestsData.fromJson(const J({
      'summary': {'tests_taken': 2, 'pass_rate': 50.0, 'average_percentage': null},
      'tests': [
        {'test_id': 'T1', 'result': 'Not taken', 'style': 'muted', 'subjects': ['Maths'], 'marks_obtained': null},
        {'test_id': 'T2', 'result': 'Full Mark', 'marks_obtained': 20.0, 'total_marks': 20.0, 'percentage': 100.0},
      ],
    }));
    expect(t.tests.first.notTaken, isTrue);
    expect(t.tests.last.percentage, 100);
    expect(t.averagePercentage, isNull);
  });

  test('home location', () {
    final h = HomeLocationData.fromJson(const J({
      'home': {'is_set': false, 'latitude': null, 'longitude': null, 'address': '12 Main Rd', 'area': 'Adyar'},
      'tuition': {'latitude': 13.01, 'longitude': 80.25},
      'siblings': [
        {'student': 'BB-2', 'student_name': 'Arjun', 'home_set': 0},
      ],
      'rules': {'max_accuracy_m': 100, 'min_distance_from_tuition_m': 150},
    }));
    expect(h.isSet, isFalse);
    expect(h.home, isNull);
    expect(h.tuition?.latitude, 13.01);
    expect(h.siblings.single.homeSet, isFalse);
    expect(h.addressLine, '12 Main Rd, Adyar');
  });

  test('profile: age as number or text', () {
    final p = ProfileData.fromJson(const J({
      'details': {'age': 12, 'date_of_birth': '2014-05-01'},
      'class': {'temporary_batch': true, 'timings': [{'day': 'Monday', 'start': '18:00', 'end': '19:30'}]},
    }));
    expect(p.age, '12');
    expect(p.temporaryBatch, isTrue);
    expect(p.timings.single.end.toString(), '19:30');
  });
}
