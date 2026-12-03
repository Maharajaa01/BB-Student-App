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

class FeesCard {
  const FeesCard({this.dueNow = 0, this.overdueMonths = 0, this.nextDue});

  final double dueNow;
  final int overdueMonths;
  final NextDue? nextDue;
}

class Dashboard {
  const Dashboard({
    this.student,
    this.siblings = const [],
    this.date,
    this.reachedHome,
    this.homeLocationSet = true,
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
            ),
    );
  }
}
