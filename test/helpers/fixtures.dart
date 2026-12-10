// Payloads shaped exactly like the live bb_tution_management.mobile_api responses
// (read from the backend source), wrapped by FakeApi in {"message": ...}.

const studentA = 'BB-2026-0299';
const studentB = 'BB-2026-0300';

Map<String, dynamic> childCard(String id, String name, String standard, {String? reachedHome}) => {
      'student': id,
      'student_name': name,
      'standard': standard,
      'batch': 'Evening',
      'gender': 'Female',
      'status': 'Active',
      'relation': 'Mother',
      'photo': null,
      'reached_home': ?reachedHome,
    };

final appConfig = {
  'api_version': '1.0',
  'min_version': '1.0.0',
  'latest_version': '1.0.0',
  'maintenance': 0,
  'support_mobile': '9876543210',
  'academy_name': 'BB Academy',
  'login_mode': 'password',
  'forgot_password': 'Forgot your password? Call the academy office and they will reset it.',
  'otp_length': 6,
  'resend_after': 30,
};

Map<String, dynamic> loginResponse({bool twoChildren = false, int mustChange = 0}) => {
      'token': 'test-token-123',
      'token_header': 'X-Parent-Token',
      'expires_in_days': 180,
      'parent': {'mobile': '98******10', 'name': 'Lakshmi', 'relation': 'Mother'},
      'must_change_password': mustChange,
      'children': [
        childCard(studentA, 'Priya Raman', '8th'),
        if (twoChildren) childCard(studentB, 'Arjun Raman', '5th'),
      ],
    };

Map<String, dynamic> childrenResponse({bool twoChildren = false}) => {
      'parent': {'mobile': '98******10', 'name': 'Lakshmi'},
      'children': [
        childCard(studentA, 'Priya Raman', '8th', reachedHome: 'pending'),
        if (twoChildren) childCard(studentB, 'Arjun Raman', '5th', reachedHome: 'not_applicable'),
      ],
    };

Map<String, dynamic> reachedHomeState(String state, {String locationMode = 'record'}) => {
      'date': '2026-12-03',
      'tuition_start_time': '18:00',
      'tuition_end_time': '19:30',
      'early_out_time': null,
      'attendance_status': 'Present',
      'available_from': '2026-12-03 19:00:00',
      'remind_at': '2026-12-03 19:50:00',
      'overdue_at': '2026-12-03 20:30:00',
      'confirmed_at': state == 'confirmed' ? '2026-12-03 19:52:10.123456' : null,
      'minutes_after_end': state == 'confirmed' ? 22 : null,
      'location_check': state == 'confirmed' ? 'At home' : null,
      'location_mode': locationMode,
      'can_confirm': state == 'pending' || state == 'overdue',
      'state': state,
      'message': switch (state) {
        'confirmed' => 'Reached home at 07:52 PM',
        'not_yet' => 'Tuition ends at 07:30 PM. You can confirm after that.',
        'not_applicable' => 'Holiday today: Karthigai Deepam',
        'missed' => 'Reached Home was not confirmed on this day.',
        _ => 'Has Priya Raman reached home? Tap to let the academy know.',
      },
    };

Map<String, dynamic> dashboard(String student, {String rh = 'pending', bool homeSet = true}) => {
      'student': childCard(student, student == studentA ? 'Priya Raman' : 'Arjun Raman', '8th'),
      'siblings': <Object>[],
      'date': '2026-12-03',
      'reached_home': reachedHomeState(rh),
      'home_location_set': homeSet,
      'today': {'attendance': 'Present', 'remarks': null},
      'cards': {
        'attendance': {
          'percentage': 92.5,
          'band': {'key': 'excellent', 'label': 'Excellent Attendance'},
          'present': 37,
          'working_days': 40,
        },
        'latest_test': {
          'test_id': 'SPT-0001',
          'date': '2026-12-01',
          'subject': 'Maths',
          'result': 'Pass Mark',
          'marks': '18/20',
        },
        'behaviour': {'good_percentage': 95.0, 'remarks': 1},
        'discipline': {'mistakes_this_month': 3, 'needs_attention': true},
        'fees': {
          'due_now': 3000.0,
          'overdue_months': 1,
          'next_due': {'label': 'January 2027', 'due_date': '2027-01-05', 'amount': 3000.0},
          'oldest_due': {'label': 'December 2026', 'due_date': '2026-12-05', 'amount': 3000.0},
        },
      },
    };

final fees = {
  'student': childCard(studentA, 'Priya Raman', '8th'),
  'academic_year': '2026-2027',
  'summary': {
    'monthly_fee': 3000.0,
    'due_day': 5,
    'total_paid': 21000.0,
    'due_now': 3000.0,
    'overdue_months': 1,
    'upcoming_total': 12000.0,
    'next_due': {'label': 'January 2027', 'due_date': '2027-01-05', 'amount': 3000.0},
    'scholarship': 0,
    'yearly_plan': null,
  },
  'months': [
    {
      'month': 'November',
      'label': 'November 2026',
      'due_date': '2026-11-05',
      'amount': 3000.0,
      'paid': 3000.0,
      'discount': 0.0,
      'outstanding': 0.0,
      'paid_on': '2026-11-04',
      'status': 'Paid',
      'is_due': false,
    },
    {
      'month': 'December',
      'label': 'December 2026',
      'due_date': '2026-12-05',
      'amount': 3000.0,
      'paid': 0.0,
      'discount': 0.0,
      'outstanding': 3000.0,
      'paid_on': null,
      'status': 'Overdue',
      'is_due': true,
    },
  ],
  'recent_receipts': [
    {
      'receipt_no': 'FI-2026-00123',
      'date': '2026-11-04',
      'amount': 3000.0,
      'discount': 0.0,
      'payment_method': 'UPI',
      'months': ['November'],
      'no_fee': 0,
      'download':
          '/api/method/bb_tution_management.mobile_api.fees.download_receipt?student=BB-2026-0299&receipt_no=FI-2026-00123',
    },
  ],
};

/// A tiny valid PDF.
final pdfBytes = '%PDF-1.4\n1 0 obj<<>>endobj\ntrailer<<>>\n%%EOF'.codeUnits;

/// toppers.get_rank on VLP points: Priya is 4th of 21 this week (and skipped
/// a study, so can't win); in the month view she is first.
Map<String, dynamic> rank({String period = 'week'}) {
  final month = period == 'month';
  Map<String, dynamic> topper(String id, String name, String gender, num points, {bool mine = false}) => {
        'student': id,
        'student_name': name,
        'gender': gender,
        'points': points,
        'percentage': 88.0,
        'tests': 3,
        'is_my_child': mine,
        'photo': null,
      };
  return {
    'student': childCard(studentA, 'Priya Raman', '8th'),
    'group': {'standard': '8TH', 'batch': 'II', 'students': 22},
    'period': period,
    'week': month ? null : '2026-11-30',
    'showing_last_week': !month,
    'month': month ? '2026-12' : null,
    'weeks': [
      {'week': '2026-12-07', 'label': '7 Dec - 13 Dec'},
      {'week': '2026-11-30', 'label': '30 Nov - 6 Dec'},
      {'week': '2026-11-23', 'label': '23 Nov - 29 Nov'},
    ],
    'months': ['2026-12', '2026-11', '2026-10'],
    'from_date': month ? '2026-12-01' : '2026-11-30',
    'to_date': month ? '2026-12-07' : '2026-12-06',
    'my_rank': {
      'rank': month ? 1 : 4,
      'out_of': 21,
      'points': month ? 206 : 52,
      'breakdown': {
        'study_points': month ? 160 : 30,
        'excellent': month ? 15 : 3,
        'completed': month ? 2 : 0,
        'incomplete': 0,
        'test_marks': month ? 56 : 22,
        'tests': 3,
        'discipline': 1,
        'discipline_parents_informed': month ? 1 : 0,
        'discipline_points': month ? -1 : -10,
        'critical': 0,
        'critical_points': 0,
      },
      'percentage': 73.3,
      'tests': 3,
      'marks_obtained': 22,
      'total_marks': 30,
      'gender_rank': month ? 1 : 2,
      'gender_out_of': 10,
      'behind_topper': month ? 0 : 5.5,
      'next_rank': month ? null : 3,
      'behind_next_rank': month ? null : 2,
      'eligible_for_winner': month,
      'not_eligible_reason': month ? null : 'Skipped 1 test/study this period, so cannot be the winner.',
    },
    'not_ranked_reason': null,
    'topper': month
        ? topper(studentA, 'Priya Raman', 'Girls', 206, mine: true)
        : topper('BB-2026-0260', 'S.SANJAI RAJ [CS]', 'Boys', 57.5),
    'toppers_by_gender': {
      'boys': topper('BB-2026-0260', 'S.SANJAI RAJ [CS]', 'Boys', month ? 190 : 57.5),
      'girls': month
          ? topper(studentA, 'Priya Raman', 'Girls', 206, mine: true)
          : topper('BB-2026-0280', 'M.EZHIL MOZHI[BIO]', 'Girls', 54),
    },
    'rules': {
      'study': {'Excellent': 10, 'Completed': 5, 'Incomplete': 0},
      'test': 'marks obtained',
      'discipline': -10,
      'discipline_parents_informed': -1,
      'critical': -100,
    },
  };
}
