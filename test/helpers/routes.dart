import 'dart:io';

import 'package:dio/dio.dart';

import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'fake_api.dart';
import 'fixtures.dart' as fx;

/// Every endpoint the app calls, answered with realistic data.
Map<String, FakeResponse Function(RequestOptions)> appRoutes({
  bool twoChildren = false,
  String rhState = 'pending',
  bool homeSet = true,
}) {
  final month = {'months': ['2026-12', '2026-11', '2026-10'], 'month': '2026-12'};
  return {
    'auth.get_app_config': (_) => FakeResponse.json(fx.appConfig),
    'auth.login': (_) => FakeResponse.json(fx.loginResponse(twoChildren: twoChildren)),
    'auth.logout': (_) => const FakeResponse.json({'ok': true}),
    'account.update_device': (_) => const FakeResponse.json({'ok': true}),
    'home.get_children': (_) => FakeResponse.json(fx.childrenResponse(twoChildren: twoChildren)),
    'home.get_dashboard': (r) => FakeResponse.json(
          fx.dashboard('${r.queryParameters['student']}', rh: rhState, homeSet: homeSet),
        ),
    // The saved home is ~30 m from FakeLocation, inside the Reached Home radius.
    'home_location.get_home_location': (_) => FakeResponse.json({
          'student': fx.childCard(fx.studentA, 'Priya Raman', '8th'),
          'home': {
            'is_set': homeSet,
            'latitude': homeSet ? 13.0502 : null,
            'longitude': homeSet ? 80.2102 : null,
          },
          'tuition': {'latitude': 13.06, 'longitude': 80.22},
          'siblings': <Object>[],
          'rules': {'max_accuracy_m': 100, 'min_distance_from_tuition_m': 150},
        }),
    'reached_home.confirm': (_) => FakeResponse.json({
          'student': fx.childCard(fx.studentA, 'Priya Raman', '8th'),
          'reached_home': fx.reachedHomeState('confirmed'),
        }),
    'fees.get_fees': (_) => FakeResponse.json(fx.fees),
    'homework.get_homework': (_) => FakeResponse.json({
          ...month,
          'student': fx.childCard(fx.studentA, 'Priya Raman', '8th'),
          'upcoming': [
            {
              'id': 'HW-2612-00001',
              'date': '2026-12-12',
              'due_date': '2026-12-12',
              'subject': 'Maths',
              'title': 'Exercise 4.2, sums 1 to 10',
              'description': 'Write the steps for every sum in the homework notebook.',
              'due_label': 'Due today',
              'is_due': true,
              'is_today': true,
            },
          ],
          'homework': [
            {
              'id': 'HW-2612-00001',
              'date': '2026-12-12',
              'due_date': '2026-12-12',
              'subject': 'Maths',
              'title': 'Exercise 4.2, sums 1 to 10',
              'description': 'Write the steps for every sum in the homework notebook.',
              'due_label': 'Due today',
              'is_due': true,
              'is_today': true,
            },
            {
              'id': 'HW-2612-00000',
              'date': '2026-12-10',
              'due_date': '2026-12-11',
              'subject': null,
              'title': 'Learn the poem',
              'description': '',
              'due_label': 'Past due date',
              'is_due': false,
              'is_today': false,
            },
          ],
        }),
    'toppers.get_rank': (r) => FakeResponse.json(fx.rank(period: '${r.queryParameters['period']}')),
    'fees.download_receipt': (_) => FakeResponse.bytes(fx.pdfBytes),
    'attendance.get_attendance': (_) => FakeResponse.json({
          ...month,
          'summary': {
            'working_days': 3,
            'attended': 2,
            'present': 1,
            'absent': 1,
            'late': 1,
            'early_outs': 0,
            'percentage': 66.7,
            'band': {'key': 'fair', 'label': 'Fair Attendance'},
            'current_streak': 0,
            'best_streak': 2,
          },
          'days': [
            {'date': '2026-12-01', 'status': 'Present', 'style': 'success', 'remarks': ''},
            {'date': '2026-12-02', 'status': 'Late', 'style': 'warning', 'remarks': 'Bus delay'},
            {'date': '2026-12-03', 'status': 'Absent', 'style': 'danger', 'remarks': ''},
          ],
          'trend': [
            {'month': '2026-10', 'marked': 22, 'attended': 21, 'percentage': 95.5},
            {'month': '2026-11', 'marked': 20, 'attended': 18, 'percentage': 90.0},
            {'month': '2026-12', 'marked': 3, 'attended': 2, 'percentage': 66.7},
          ],
        }),
    'performance.get_performance': (_) => FakeResponse.json({
          ...month,
          'overall_score': 88.0,
          'cards': [
            {
              'category': 'Study',
              'label': 'Study',
              'entries': 10,
              'concerns': 1,
              'score': 90.0,
              'results': [
                {'result': 'Excellent', 'count': 6, 'is_concern': false, 'style': 'success'},
                {'result': 'Not Completed', 'count': 1, 'is_concern': true, 'style': 'danger'},
              ],
            },
          ],
          'days': [
            {
              'date': '2026-12-02',
              'entries': [
                {
                  'category': 'H.W',
                  'label': 'Home Work',
                  'result': 'Completed',
                  'style': 'info',
                  'is_concern': false,
                  'covered': 'Maths: Fractions and decimals, exercise 3.2',
                  'remarks': 'Neat work',
                },
              ],
            },
          ],
        }),
    'class_tests.get_tests': (_) => FakeResponse.json({
          ...month,
          'summary': {
            'tests_taken': 2,
            'not_taken': 1,
            'full_marks': 1,
            'passed': 2,
            'failed': 0,
            'pass_rate': 100.0,
            'average_percentage': 92.5,
          },
          'by_subject': [
            {'subject': 'Mathematics', 'tests': 2, 'passed': 2, 'failed': 0, 'average_percentage': 92.5},
          ],
          'tests': [
            {
              'test_id': 'SPT-1',
              'date': '2026-12-01',
              'subjects': ['Mathematics'],
              'covered': 'Chapter 3: Fractions',
              'result': 'Full Mark',
              'style': 'success',
              'marks_obtained': 20.0,
              'total_marks': 20.0,
              'pass_marks': 10.0,
              'percentage': 100.0,
              'remarks': '',
            },
            {
              'test_id': 'SPT-2',
              'date': '2026-12-02',
              'subjects': ['Science'],
              'covered': '',
              'result': 'Not taken',
              'style': 'muted',
              'marks_obtained': null,
              'total_marks': null,
              'percentage': null,
              'remarks': 'Absent',
            },
          ],
        }),
    'behaviour.get_behaviour': (_) => FakeResponse.json({
          ...month,
          'summary': {
            'graded_days': 10,
            'good_days': 9,
            'discipline_days': 1,
            'critical_days': 0,
            'good_percentage': 90.0,
            'rating': {'key': 'good', 'label': 'Good behaviour'},
          },
          'top_reasons': [
            {'reason': 'Talking in class', 'count': 1},
          ],
          'incidents': [
            {
              'date': '2026-12-02',
              'result': 'Discipline',
              'style': 'warning',
              'remarks': 'Was talking during the test',
              'reasons': ['Talking in class'],
            },
          ],
        }),
    'discipline.get_discipline': (_) => const FakeResponse.json({
          'thresholds': {'call': 3, 'meeting': 5, 'review': 10},
          'this_month': {
            'month': '2026-12',
            'label': 'December 2026',
            'mistakes': 4,
            'breakdown': {'test': 1, 'study': 2, 'behaviour': 1},
            'style': 'info',
            'message': "The academy will call you about this month's mistakes.",
            'closed': false,
            'follow_up': [
              {'step': 'Call', 'done': true, 'on': '2026-12-02'},
              {'step': 'Parent meeting', 'done': false, 'on': null},
            ],
          },
          'months': <Object>[],
          'late_permissions': [
            {'date': '2026-11-10', 'time': '18:20', 'late_reason': 'School event'},
          ],
          'discipline_permissions': <Object>[],
        }),
    'profile.get_profile': (_) => FakeResponse.json({
          'student': fx.childCard(fx.studentA, 'Priya Raman', '8th'),
          'details': {
            'admission_number': 'BB-2026-0299',
            'admission_date': '2026-04-10',
            'date_of_birth': '2014-05-01',
            'age': 12,
            'blood_group': 'B+',
            'academic_year': '2026-2027',
            'school': 'Kendriya Vidyalaya, Adyar',
            'address': '12, 3rd Cross Street, Gandhi Nagar',
            'area': 'Adyar',
            'skills': 'Chess, Drawing, Carnatic music',
            'achievements': 'District chess runner-up\nScience fair – 2nd prize',
          },
          'class': {
            'standard': '8th',
            'batch': 'Evening',
            'temporary_batch': true,
            'timings': [
              {'day': 'Monday', 'start': '18:00', 'end': '19:30'},
              {'day': 'Saturday', 'start': '16:00', 'end': '18:00'},
            ],
          },
          'contacts': [
            {'relation': 'Mother', 'name': 'Lakshmi Raman', 'mobile': '98******10', 'occupation': 'Teacher'},
          ],
          'update_note': 'To change any detail, please contact the academy office.',
        }),
  };
}

/// Documents folder for receipt downloads in tests.
class FakePathProvider extends PathProviderPlatform with MockPlatformInterfaceMixin {
  FakePathProvider(this.dir);

  final Directory dir;

  @override
  Future<String?> getApplicationDocumentsPath() async => dir.path;

  @override
  Future<String?> getTemporaryPath() async => dir.path;

  @override
  Future<String?> getApplicationSupportPath() async => dir.path;
}
