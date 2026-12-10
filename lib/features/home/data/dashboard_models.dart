import '../../../core/data/child.dart';
import '../../../core/utils/json.dart';
import '../../reached_home/data/reached_home_models.dart';

class Band {
  const Band({this.key, this.label});

  final String? key;
  final String? label;

  static Band? tryParse(J? j) => j == null || j.isEmpty ? null : Band(key: j.str('key'), label: j.str('label'));
}

class NextDue {
  const NextDue({this.label, this.dueDate, this.amount});

  final String? label;
  final DateTime? dueDate;
  final double? amount;

  static NextDue? tryParse(J? j) =>
      j == null || j.isEmpty ? null : NextDue(label: j.str('label'), dueDate: j.date('due_date'), amount: j.dbl('amount'));
}

class ChildrenData {
  const ChildrenData({this.parentName, this.parentMobile, this.children = const []});

  final String? parentName;
  final String? parentMobile;
  final List<Child> children;

  factory ChildrenData.fromJson(J j) => ChildrenData(
        parentName: j.obj('parent').str('name'),
        parentMobile: j.obj('parent').str('mobile'),
        children: Child.listFrom(j, 'children'),
      );
}

class AttendanceCard {
  const AttendanceCard({this.percentage, this.band, this.present, this.workingDays});

  final double? percentage;
  final Band? band;
  final int? present;
  final int? workingDays;
}

class LatestTestCard {
  const LatestTestCard({this.testId, this.date, this.subject, this.result, this.marks});

  final String? testId;
  final DateTime? date;
  final String? subject;
  final String? result;

  /// "18/20"
  final String? marks;
}

class BehaviourCard {
  const BehaviourCard({this.goodPercentage, this.remarks});

  final double? goodPercentage;
  final int? remarks;
}

class DisciplineCard {
  const DisciplineCard({this.mistakesThisMonth = 0, this.needsAttention = false});

  final int mistakesThisMonth;
  final bool needsAttention;
}

/// A parent meeting the academy has asked for that has not happened yet.
/// Home keeps showing it until the staff record that the parent came in.
enum ParentMeetingKind { mistakes, attendance }

class ParentMeeting {
  const ParentMeeting({
    required this.kind,
    this.month,
    this.categories = const [],
    this.count = 0,
    this.informed = false,
    this.informedOn,
  });

  final ParentMeetingKind kind;

  /// "2026-11"
  final String? month;

  /// For [ParentMeetingKind.mistakes]: the categories that reached 5, worst
  /// first, as (`test` | `study` | `behaviour`, count).
  final List<({String category, int count})> categories;

  /// Mistakes in the worst category, or Absent + Late days.
  final int count;

  /// The academy has already told the parent about it.
  final bool informed;
  final DateTime? informedOn;

  static List<ParentMeeting> listFrom(J j, String key) => [
        for (final m in j.list(key))
          if (_kind(m.str('kind')) case final kind?)
            ParentMeeting(
              kind: kind,
              month: m.str('month'),
              categories: [
                for (final c in m.list('categories'))
                  if (c.str('category') case final category?) (category: category, count: c.integer('count') ?? 0),
              ],
              count: m.integer('count') ?? 0,
              informed: m.boolean('informed'),
              informedOn: m.dateTime('informed_on'),
            ),
      ];

  static ParentMeetingKind? _kind(String? s) => switch (s) {
        'mistakes' => ParentMeetingKind.mistakes,
        'attendance' => ParentMeetingKind.attendance,
        _ => null,
      };
}

/// A holiday announced for the child, today or in the coming weeks.
/// Consecutive days with the same reason arrive as one range.
class Holiday {
  const Holiday({
    required this.fromDate,
    required this.toDate,
    this.type,
    this.reason,
    this.personal = false,
    this.days = 1,
    this.startsIn = 0,
  });

  final DateTime fromDate;
  final DateTime toDate;

  /// "Rain", "Government Holiday", …; null for the child's own leave.
  final String? type;
  final String? reason;

  /// Leave for this child alone (Student Holiday), not the whole class.
  final bool personal;
  final int days;

  /// 0 = today, 1 = tomorrow.
  final int startsIn;

  static List<Holiday> listFrom(J j, String key) => [
        for (final h in j.list(key))
          if (h.date('from_date') case final from?)
            Holiday(
              fromDate: from,
              toDate: h.date('to_date') ?? from,
              type: h.str('holiday_type'),
              reason: h.str('reason'),
              personal: h.boolean('personal'),
              days: h.integer('days') ?? 1,
              startsIn: h.integer('starts_in') ?? 0,
            ),
      ];
}

class FeesCard {
  const FeesCard({this.dueNow = 0, this.overdueMonths = 0, this.nextDue, this.oldestDue});

  final double dueNow;
  final int overdueMonths;
  final NextDue? nextDue;

  /// The earliest month still unpaid past its due date.
  final NextDue? oldestDue;
}

class Dashboard {
  const Dashboard({
    this.student,
    this.siblings = const [],
    this.date,
    this.reachedHome,
    this.homeLocationSet = true,
    this.parentMeetings = const [],
    this.holidays = const [],
    this.todayAttendance,
    this.todayRemarks,
    this.attendance,
    this.latestTest,
    this.behaviour,
    this.discipline = const DisciplineCard(),
    this.fees,
  });

  final Child? student;
  final List<Child> siblings;
  final DateTime? date;
  final ReachedHomeState? reachedHome;
  final bool homeLocationSet;

  /// Missing on older servers: then there is nothing to show.
  final List<ParentMeeting> parentMeetings;

  /// Missing on older servers: then there is nothing to show.
  final List<Holiday> holidays;
  final String? todayAttendance;
  final String? todayRemarks;
  final AttendanceCard? attendance;
  final LatestTestCard? latestTest;
  final BehaviourCard? behaviour;
  final DisciplineCard discipline;
  final FeesCard? fees;

  factory Dashboard.fromJson(J j) {
    final cards = j.obj('cards');
    final att = cards.objOrNull('attendance');
    final test = cards.objOrNull('latest_test');
    final beh = cards.objOrNull('behaviour');
    final dis = cards.obj('discipline');
    final fee = cards.objOrNull('fees');
    final rh = j.objOrNull('reached_home');
    return Dashboard(
      student: Child.tryParse(j.obj('student')),
      siblings: Child.listFrom(j, 'siblings'),
      date: j.date('date'),
      reachedHome: rh == null ? null : ReachedHomeState.fromJson(rh),
      // Missing means unknown: do not nag.
      homeLocationSet: j.boolean('home_location_set', fallback: true),
      parentMeetings: ParentMeeting.listFrom(j, 'parent_meetings'),
      holidays: Holiday.listFrom(j, 'holidays'),
      todayAttendance: j.obj('today').str('attendance'),
      todayRemarks: j.obj('today').str('remarks'),
      attendance: att == null
          ? null
          : AttendanceCard(
              percentage: att.dbl('percentage'),
              band: Band.tryParse(att.objOrNull('band')),
              present: att.integer('present'),
              workingDays: att.integer('working_days'),
            ),
      latestTest: test == null
          ? null
          : LatestTestCard(
              testId: test.str('test_id'),
              date: test.date('date'),
              subject: test.str('subject'),
              result: test.str('result'),
              marks: test.str('marks'),
            ),
      behaviour: beh == null
          ? null
          : BehaviourCard(goodPercentage: beh.dbl('good_percentage'), remarks: beh.integer('remarks')),
      discipline: DisciplineCard(
        mistakesThisMonth: dis.integer('mistakes_this_month') ?? 0,
        needsAttention: dis.boolean('needs_attention'),
      ),
      fees: fee == null
          ? null
          : FeesCard(
              dueNow: fee.dbl('due_now') ?? 0,
              overdueMonths: fee.integer('overdue_months') ?? 0,
              nextDue: NextDue.tryParse(fee.objOrNull('next_due')),
              oldestDue: NextDue.tryParse(fee.objOrNull('oldest_due')),
            ),
    );
  }
}
