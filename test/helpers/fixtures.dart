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

/// toppers.get_rank: Priya is 4th of 21; the year view has her on top.
Map<String, dynamic> rank({String period = 'month'}) {
  final year = period == 'year';
  Map<String, dynamic> topper(String id, String name, String gender, double pct, {bool mine = false}) => {
        'student': id,
        'student_name': name,
        'gender': gender,
        'percentage': pct,
        'tests': 9,
        'is_my_child': mine,
        'photo': null,
      };
  return {
    'student': childCard(studentA, 'Priya Raman', '8th'),
    'group': {'standard': '8TH', 'batch': 'II', 'students': 22},
    'period': year ? 'year' : 'month',
    'month': year ? null : '2026-12',
    'months': ['2026-12', '2026-11', '2026-10'],
    'tests_held': 9,
    'min_tests_to_rank': 5,
    'my_rank': {
      'rank': year ? 1 : 4,
      'out_of': 21,
      'percentage': year ? 96.2 : 78.3,
      'tests': 8,
      'marks_obtained': 62.5,
      'total_marks': 80.0,
      'gender_rank': year ? 1 : 2,
      'gender_out_of': 10,
      'behind_topper': year ? 0.0 : 11.7,
      'next_rank': year ? null : 3,
      'behind_next_rank': year ? null : 1.7,
    },
    'not_ranked_reason': null,
    'topper': year
        ? topper(studentA, 'Priya Raman', 'Girls', 96.2, mine: true)
        : topper('BB-2026-0260', 'S.SANJAI RAJ [CS]', 'Boys', 90.0),
    'toppers_by_gender': {
      'boys': topper('BB-2026-0260', 'S.SANJAI RAJ [CS]', 'Boys', 90.0),
      'girls': year
          ? topper(studentA, 'Priya Raman', 'Girls', 96.2, mine: true)
          : topper('BB-2026-0290', 'V.VELANTINA PAULINE LOBO [BIO]', 'Girls', 83.3),
    },
  };
}
