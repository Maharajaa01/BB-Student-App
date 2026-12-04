import '../../../core/utils/ist.dart';
import '../../../core/utils/json.dart';

enum ReachedHomeKind {
  pending,
  overdue,
  notYet,
  confirmed,
  notApplicable,
  missed,
  unknown;

  static ReachedHomeKind parse(String? s) => switch (s) {
    'pending' => ReachedHomeKind.pending,
    'overdue' => ReachedHomeKind.overdue,
    'not_yet' => ReachedHomeKind.notYet,
    'confirmed' => ReachedHomeKind.confirmed,
    'not_applicable' => ReachedHomeKind.notApplicable,
    'missed' => ReachedHomeKind.missed,
    _ => ReachedHomeKind.unknown,
  };

  /// States that still want a tap today.
  bool get awaitingConfirm =>
      this == ReachedHomeKind.pending || this == ReachedHomeKind.overdue || this == ReachedHomeKind.notYet;
}

enum LocationMode {
  off,
  record,
  required;

  static LocationMode parse(String? s) => switch (s) {
    'off' => LocationMode.off,
    'required' => LocationMode.required,
    _ => LocationMode.record,
  };
}

class ReachedHomeState {
  const ReachedHomeState({
    required this.kind,
    this.date,
    this.message,
    this.tuitionStartTime,
    this.tuitionEndTime,
    this.earlyOutTime,
    this.attendanceStatus,
    this.classStartedAt,
    this.classEndedAt,
    this.availableFrom,
    this.remindAt,
    this.overdueAt,
    this.confirmedAt,
    this.minutesAfterEnd,
    this.locationCheck,
    this.locationMode = LocationMode.record,
    this.canConfirm = false,
  });

  final ReachedHomeKind kind;
  final DateTime? date;
  final String? message;
  final TimeOfDayValue? tuitionStartTime;
  final TimeOfDayValue? tuitionEndTime;
  final TimeOfDayValue? earlyOutTime;
  final String? attendanceStatus;

  /// When staff tapped Class Started / Class Ended (null on older servers,
  /// or when the academy runs on the timetable instead).
  final DateTime? classStartedAt;
  final DateTime? classEndedAt;

  /// Instants (converted from IST).
  final DateTime? availableFrom;
  final DateTime? remindAt;
  final DateTime? overdueAt;
  final DateTime? confirmedAt;

  final int? minutesAfterEnd;

  /// "At home" | "Away from home" | "No phone location" | "Home not set".
  final String? locationCheck;
  final LocationMode locationMode;
  final bool canConfirm;

  /// When class ended today (early-out wins).
  TimeOfDayValue? get endedAt => earlyOutTime ?? tuitionEndTime;

  String get dateKey => Ist.dateKey(date ?? Ist.today());

  factory ReachedHomeState.fromJsonMap(JsonMap m) => ReachedHomeState.fromJson(J.of(m));

  factory ReachedHomeState.fromJson(J j) {
    final kind = ReachedHomeKind.parse(j.str('state'));
    return ReachedHomeState(
      kind: kind,
      date: j.date('date'),
      message: j.str('message'),
      tuitionStartTime: j.time('tuition_start_time'),
      tuitionEndTime: j.time('tuition_end_time'),
      earlyOutTime: j.time('early_out_time'),
      attendanceStatus: j.str('attendance_status'),
      classStartedAt: j.dateTime('class_started_at'),
      classEndedAt: j.dateTime('class_ended_at'),
      availableFrom: j.dateTime('available_from'),
      remindAt: j.dateTime('remind_at'),
      overdueAt: j.dateTime('overdue_at'),
      confirmedAt: j.dateTime('confirmed_at'),
      minutesAfterEnd: j.integer('minutes_after_end'),
      locationCheck: j.str('location_check'),
      locationMode: LocationMode.parse(j.str('location_mode')),
      // Older payloads may omit can_confirm; pending/overdue imply it.
      canConfirm: j.boolean(
        'can_confirm',
        fallback: kind == ReachedHomeKind.pending || kind == ReachedHomeKind.overdue,
      ),
    );
  }
}

class ReachedHomeDay {
  const ReachedHomeDay({
    this.date,
    this.confirmedAt,
    this.tuitionEndTime,
    this.minutesAfterEnd,
    this.confirmedByRelation,
    this.locationCheck,
    this.distanceFromHome,
  });

  final DateTime? date;
  final DateTime? confirmedAt;
  final TimeOfDayValue? tuitionEndTime;
  final int? minutesAfterEnd;
  final String? confirmedByRelation;
  final String? locationCheck;
  final int? distanceFromHome;

  factory ReachedHomeDay.fromJson(J j) => ReachedHomeDay(
    date: j.date('date'),
    confirmedAt: j.dateTime('confirmed_at'),
    tuitionEndTime: j.time('tuition_end_time'),
    minutesAfterEnd: j.integer('minutes_after_end'),
    confirmedByRelation: j.str('confirmed_by_relation'),
    locationCheck: j.str('location_check'),
    distanceFromHome: j.integer('distance_from_home'),
  );
}

class ReachedHomeHistory {
  const ReachedHomeHistory({this.month, this.confirmedDays = 0, this.averageMinutes, this.days = const []});

  final String? month;
  final int confirmedDays;
  final int? averageMinutes;
  final List<ReachedHomeDay> days;

  factory ReachedHomeHistory.fromJson(J j) => ReachedHomeHistory(
    month: j.str('month'),
    confirmedDays: j.integer('confirmed_days') ?? 0,
    averageMinutes: j.integer('average_minutes_to_home'),
    days: j.listOf('days', ReachedHomeDay.fromJson),
  );
}
