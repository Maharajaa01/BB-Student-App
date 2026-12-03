import '../../../core/utils/json.dart';
import '../../reached_home/data/reached_home_models.dart';

/// A standard + batch's class on one day, as staff started / ended it.
class ClassSessionInfo {
  const ClassSessionInfo({
    this.standard,
    this.batch,
    this.status,
    this.startedAt,
    this.startedBy,
    this.endedAt,
    this.endedBy,
    this.durationMinutes,
  });

  final String? standard;
  final String? batch;

  /// "Started" or "Ended".
  final String? status;
  final DateTime? startedAt;
  final String? startedBy;
  final DateTime? endedAt;
  final String? endedBy;
  final int? durationMinutes;

  bool get isEnded => endedAt != null || status == 'Ended';

  factory ClassSessionInfo.fromJson(J j) => ClassSessionInfo(
    standard: j.str('standard'),
    batch: j.str('batch'),
    status: j.str('status'),
    startedAt: j.dateTime('started_at'),
    startedBy: j.str('started_by'),
    endedAt: j.dateTime('ended_at'),
    endedBy: j.str('ended_by'),
    durationMinutes: j.integer('duration_minutes'),
  );
}

class StaffOptions {
  const StaffOptions({this.staffName, this.standards = const [], this.batches = const [], this.sessions = const []});

  final String? staffName;
  final List<String> standards;
  final List<String> batches;

  /// Today's classes across the academy.
  final List<ClassSessionInfo> sessions;

  factory StaffOptions.fromJson(J j) => StaffOptions(
    staffName: j.obj('staff').str('full_name'),
    standards: j.strings('standards'),
    batches: j.strings('batches'),
    sessions: j.listOf('sessions', ClassSessionInfo.fromJson),
  );
}

class BoardSummary {
  const BoardSummary({
    this.total = 0,
    this.reached = 0,
    this.waiting = 0,
    this.overdue = 0,
    this.notYet = 0,
    this.missed = 0,
    this.absent = 0,
    this.withoutApp = 0,
    this.averageMinutes,
    this.longestMinutes,
  });

  final int total;
  final int reached;

  /// Class ended, parent has not confirmed (overdue included).
  final int waiting;
  final int overdue;
  final int notYet;
  final int missed;
  final int absent;
  final int withoutApp;
  final int? averageMinutes;
  final int? longestMinutes;

  /// Students expected home today (everyone not absent / on holiday).
  int get expected => reached + waiting + notYet + missed;

  factory BoardSummary.fromJson(J j) => BoardSummary(
    total: j.integer('total') ?? 0,
    reached: j.integer('reached') ?? 0,
    waiting: j.integer('waiting') ?? 0,
    overdue: j.integer('overdue') ?? 0,
    notYet: j.integer('not_yet') ?? 0,
    missed: j.integer('missed') ?? 0,
    absent: j.integer('absent') ?? 0,
    withoutApp: j.integer('without_app') ?? 0,
    averageMinutes: j.integer('average_minutes'),
    longestMinutes: j.integer('longest_minutes'),
  );
}

class BoardStudent {
  const BoardStudent({
    required this.id,
    required this.name,
    required this.kind,
    this.attendanceStatus,
    this.message,
    this.confirmedAt,
    this.minutesAfterEnd,
    this.confirmedByRelation,
    this.locationCheck,
    this.distanceFromHome,
    this.earlyOutTime,
    this.hasApp = false,
    this.contact,
  });

  final String id;
  final String name;
  final ReachedHomeKind kind;
  final String? attendanceStatus;
  final String? message;
  final DateTime? confirmedAt;

  /// Minutes from Class Ended (or the early-out time) to the parent's tap.
  final int? minutesAfterEnd;
  final String? confirmedByRelation;
  final String? locationCheck;
  final int? distanceFromHome;
  final TimeOfDayValue? earlyOutTime;
  final bool hasApp;
  final String? contact;

  bool get isAbsent =>
      kind == ReachedHomeKind.notApplicable && (attendanceStatus == 'Absent' || attendanceStatus == 'Discontinued');

  bool get reached => kind == ReachedHomeKind.confirmed;

  /// Class is over and nobody has confirmed: the ones to call.
  bool get notReached =>
      kind == ReachedHomeKind.pending || kind == ReachedHomeKind.overdue || kind == ReachedHomeKind.missed;

  factory BoardStudent.fromJson(J j) => BoardStudent(
    id: j.str('student') ?? '',
    name: j.str('student_name') ?? j.str('student') ?? '',
    kind: ReachedHomeKind.parse(j.str('state')),
    attendanceStatus: j.str('attendance_status'),
    message: j.str('message'),
    confirmedAt: j.dateTime('confirmed_at'),
    minutesAfterEnd: j.integer('minutes_after_end'),
    confirmedByRelation: j.str('confirmed_by_relation'),
    locationCheck: j.str('location_check'),
    distanceFromHome: j.integer('distance_from_home'),
    earlyOutTime: j.time('early_out_time'),
    hasApp: j.boolean('has_app'),
    contact: j.str('contact'),
  );
}

class StaffBoard {
  const StaffBoard({
    this.date,
    this.isToday = true,
    this.standard,
    this.batch,
    this.session,
    this.summary = const BoardSummary(),
    this.students = const [],
  });

  final DateTime? date;
  final bool isToday;
  final String? standard;
  final String? batch;
  final ClassSessionInfo? session;
  final BoardSummary summary;
  final List<BoardStudent> students;

  factory StaffBoard.fromJson(J j) => StaffBoard(
    date: j.date('date'),
    isToday: j.boolean('is_today', fallback: true),
    standard: j.str('standard'),
    batch: j.str('batch'),
    session: j.objOrNull('class_session') == null ? null : ClassSessionInfo.fromJson(j.obj('class_session')),
    summary: BoardSummary.fromJson(j.obj('summary')),
    students: j.listOf('students', BoardStudent.fromJson),
  );
}
