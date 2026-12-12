import '../../../core/utils/json.dart';
import '../../home/data/dashboard_models.dart';

// ---------------------------------------------------------------- attendance

class AttendanceDay {
  const AttendanceDay({this.date, this.status, this.style, this.remarks, this.earlyOutTime, this.earlyOutReason});

  final DateTime? date;
  final String? status;
  final String? style;
  final String? remarks;
  final TimeOfDayValue? earlyOutTime;
  final String? earlyOutReason;

  factory AttendanceDay.fromJson(J j) => AttendanceDay(
        date: j.date('date'),
        status: j.str('status'),
        style: j.str('style'),
        remarks: j.str('remarks'),
        earlyOutTime: j.time('early_out_time'),
        earlyOutReason: j.str('early_out_reason'),
      );
}

class TrendPoint {
  const TrendPoint({this.month, this.marked, this.attended, this.percentage});

  final String? month;
  final int? marked;
  final int? attended;
  final double? percentage;

  factory TrendPoint.fromJson(J j) {
    final marked = j.integer('marked');
    final attended = j.integer('attended');
    return TrendPoint(
      month: j.str('month'),
      marked: marked,
      attended: attended,
      // The trend rows may come without a percentage: derive it.
      percentage: j.dbl('percentage') ??
          (marked != null && marked > 0 && attended != null ? attended * 100 / marked : null),
    );
  }
}

class AttendanceData {
  const AttendanceData({
    this.month,
    this.months = const [],
    this.workingDays = 0,
    this.attended = 0,
    this.present = 0,
    this.absent = 0,
    this.late = 0,
    this.earlyOuts = 0,
    this.percentage,
    this.band,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.days = const [],
    this.trend = const [],
  });

  final String? month;
  final List<String> months;
  final int workingDays;
  final int attended;
  final int present;
  final int absent;
  final int late;
  final int earlyOuts;
  final double? percentage;
  final Band? band;
  final int currentStreak;
  final int bestStreak;
  final List<AttendanceDay> days;
  final List<TrendPoint> trend;

  factory AttendanceData.fromJson(J j) {
    final s = j.obj('summary');
    return AttendanceData(
      month: j.str('month'),
      months: j.strings('months'),
      workingDays: s.integer('working_days') ?? 0,
      attended: s.integer('attended') ?? 0,
      present: s.integer('present') ?? 0,
      absent: s.integer('absent') ?? 0,
      late: s.integer('late') ?? 0,
      earlyOuts: s.integer('early_outs') ?? 0,
      percentage: s.dbl('percentage'),
      band: Band.tryParse(s.objOrNull('band')),
      currentStreak: s.integer('current_streak') ?? 0,
      bestStreak: s.integer('best_streak') ?? 0,
      days: j.listOf('days', AttendanceDay.fromJson),
      trend: j.listOf('trend', TrendPoint.fromJson),
    );
  }
}

// --------------------------------------------------------------- performance

class ResultCount {
  const ResultCount({this.result, this.count = 0, this.isConcern = false, this.style});

  final String? result;
  final int count;
  final bool isConcern;
  final String? style;

  factory ResultCount.fromJson(J j) => ResultCount(
        result: j.str('result'),
        count: j.integer('count') ?? 0,
        isConcern: j.boolean('is_concern'),
        style: j.str('style'),
      );
}

class PerformanceCard {
  const PerformanceCard({this.category, this.label, this.entries = 0, this.concerns = 0, this.score, this.results = const []});

  final String? category;
  final String? label;
  final int entries;
  final int concerns;
  final double? score;
  final List<ResultCount> results;

  factory PerformanceCard.fromJson(J j) => PerformanceCard(
        category: j.str('category'),
        label: j.str('label'),
        entries: j.integer('entries') ?? 0,
        concerns: j.integer('concerns') ?? 0,
        score: j.dbl('score'),
        results: j.listOf('results', ResultCount.fromJson),
      );
}

class PerformanceEntry {
  const PerformanceEntry({this.category, this.label, this.result, this.style, this.isConcern = false, this.covered, this.remarks});

  final String? category;
  final String? label;
  final String? result;
  final String? style;
  final bool isConcern;
  final String? covered;
  final String? remarks;

  factory PerformanceEntry.fromJson(J j) => PerformanceEntry(
        category: j.str('category'),
        label: j.str('label'),
        result: j.str('result'),
        style: j.str('style'),
        isConcern: j.boolean('is_concern'),
        covered: j.str('covered'),
        remarks: j.str('remarks'),
      );
}

class PerformanceDay {
  const PerformanceDay({this.date, this.entries = const []});

  final DateTime? date;
  final List<PerformanceEntry> entries;

  factory PerformanceDay.fromJson(J j) =>
      PerformanceDay(date: j.date('date'), entries: j.listOf('entries', PerformanceEntry.fromJson));
}

class PerformanceData {
  const PerformanceData({this.month, this.months = const [], this.overallScore, this.cards = const [], this.days = const []});

  final String? month;
  final List<String> months;
  final double? overallScore;
  final List<PerformanceCard> cards;
  final List<PerformanceDay> days;

  factory PerformanceData.fromJson(J j) => PerformanceData(
        month: j.str('month'),
        months: j.strings('months'),
        overallScore: j.dbl('overall_score'),
        cards: j.listOf('cards', PerformanceCard.fromJson),
        days: j.listOf('days', PerformanceDay.fromJson),
      );
}

// --------------------------------------------------------------------- tests

class TestItem {
  const TestItem({
    this.testId,
    this.date,
    this.subjects = const [],
    this.covered,
    this.result,
    this.style,
    this.marksObtained,
    this.totalMarks,
    this.passMarks,
    this.percentage,
    this.remarks,
  });

  final String? testId;
  final DateTime? date;
  final List<String> subjects;
  final String? covered;
  final String? result;
  final String? style;
  final double? marksObtained;
  final double? totalMarks;
  final double? passMarks;
  final double? percentage;
  final String? remarks;

  bool get notTaken => result == 'Not taken';

  factory TestItem.fromJson(J j) => TestItem(
        testId: j.str('test_id'),
        date: j.date('date'),
        subjects: j.strings('subjects'),
        covered: j.str('covered'),
        result: j.str('result'),
        style: j.str('style'),
        marksObtained: j.dbl('marks_obtained'),
        totalMarks: j.dbl('total_marks'),
        passMarks: j.dbl('pass_marks'),
        percentage: j.dbl('percentage'),
        remarks: j.str('remarks'),
      );
}

class SubjectStat {
  const SubjectStat({this.subject, this.tests = 0, this.passed = 0, this.failed = 0, this.averagePercentage});

  final String? subject;
  final int tests;
  final int passed;
  final int failed;
  final double? averagePercentage;

  factory SubjectStat.fromJson(J j) => SubjectStat(
        subject: j.str('subject'),
        tests: j.integer('tests') ?? 0,
        passed: j.integer('passed') ?? 0,
        failed: j.integer('failed') ?? 0,
        averagePercentage: j.dbl('average_percentage'),
      );
}

class TestsData {
  const TestsData({
    this.month,
    this.months = const [],
    this.testsTaken = 0,
    this.notTaken = 0,
    this.fullMarks = 0,
    this.passed = 0,
    this.failed = 0,
    this.passRate,
    this.averagePercentage,
    this.bySubject = const [],
    this.tests = const [],
  });

  final String? month;
  final List<String> months;
  final int testsTaken;
  final int notTaken;
  final int fullMarks;
  final int passed;
  final int failed;
  final double? passRate;
  final double? averagePercentage;
  final List<SubjectStat> bySubject;
  final List<TestItem> tests;

  factory TestsData.fromJson(J j) {
    final s = j.obj('summary');
    return TestsData(
      month: j.str('month'),
      months: j.strings('months'),
      testsTaken: s.integer('tests_taken') ?? 0,
      notTaken: s.integer('not_taken') ?? 0,
      fullMarks: s.integer('full_marks') ?? 0,
      passed: s.integer('passed') ?? 0,
      failed: s.integer('failed') ?? 0,
      passRate: s.dbl('pass_rate'),
      averagePercentage: s.dbl('average_percentage'),
      bySubject: j.listOf('by_subject', SubjectStat.fromJson),
      tests: j.listOf('tests', TestItem.fromJson),
    );
  }
}

// ----------------------------------------------------------------- behaviour

class ReasonCount {
  const ReasonCount({this.reason, this.count = 0});

  final String? reason;
  final int count;

  factory ReasonCount.fromJson(J j) => ReasonCount(reason: j.str('reason'), count: j.integer('count') ?? 0);
}

class Incident {
  const Incident({this.date, this.result, this.style, this.remarks, this.reasons = const []});

  final DateTime? date;
  final String? result;
  final String? style;
  final String? remarks;
  final List<String> reasons;

  factory Incident.fromJson(J j) => Incident(
        date: j.date('date'),
        result: j.str('result'),
        style: j.str('style'),
        remarks: j.str('remarks'),
        reasons: j.strings('reasons'),
      );
}

class BehaviourData {
  const BehaviourData({
    this.month,
    this.months = const [],
    this.gradedDays = 0,
    this.goodDays = 0,
    this.disciplineDays = 0,
    this.criticalDays = 0,
    this.goodPercentage,
    this.rating,
    this.topReasons = const [],
    this.incidents = const [],
  });

  final String? month;
  final List<String> months;
  final int gradedDays;
  final int goodDays;
  final int disciplineDays;
  final int criticalDays;
  final double? goodPercentage;
  final Band? rating;
  final List<ReasonCount> topReasons;
  final List<Incident> incidents;

  factory BehaviourData.fromJson(J j) {
    final s = j.obj('summary');
    return BehaviourData(
      month: j.str('month'),
      months: j.strings('months'),
      gradedDays: s.integer('graded_days') ?? 0,
      goodDays: s.integer('good_days') ?? 0,
      disciplineDays: s.integer('discipline_days') ?? 0,
      criticalDays: s.integer('critical_days') ?? 0,
      goodPercentage: s.dbl('good_percentage'),
      rating: Band.tryParse(s.objOrNull('rating')),
      topReasons: j.listOf('top_reasons', ReasonCount.fromJson),
      incidents: j.listOf('incidents', Incident.fromJson),
    );
  }
}

// ---------------------------------------------------------------- discipline

class FollowUp {
  const FollowUp({this.step, this.done = false, this.on});

  final String? step;
  final bool done;
  final DateTime? on;

  factory FollowUp.fromJson(J j) => FollowUp(step: j.str('step'), done: j.boolean('done'), on: j.date('on'));
}

class MistakeMonth {
  const MistakeMonth({
    this.month,
    this.label,
    this.mistakes = 0,
    this.test,
    this.study,
    this.behaviour,
    this.style,
    this.message,
    this.closed = false,
    this.followUp = const [],
    this.lastMistakeOn,
  });

  final String? month;
  final String? label;
  final int mistakes;
  final int? test;
  final int? study;
  final int? behaviour;
  final String? style;
  final String? message;
  final bool closed;
  final List<FollowUp> followUp;
  final DateTime? lastMistakeOn;

  bool get hasBreakdown => test != null || study != null || behaviour != null;

  factory MistakeMonth.fromJson(J j) {
    final b = j.obj('breakdown');
    return MistakeMonth(
      month: j.str('month'),
      label: j.str('label'),
      mistakes: j.integer('mistakes') ?? 0,
      test: b.integer('test'),
      study: b.integer('study'),
      behaviour: b.integer('behaviour'),
      style: j.str('style'),
      message: j.str('message'),
      closed: j.boolean('closed'),
      followUp: j.listOf('follow_up', FollowUp.fromJson),
      lastMistakeOn: j.date('last_mistake_on'),
    );
  }
}

class LatePermission {
  const LatePermission({this.date, this.time, this.reason});

  final DateTime? date;
  final TimeOfDayValue? time;
  final String? reason;

  factory LatePermission.fromJson(J j) =>
      LatePermission(date: j.date('date'), time: j.time('time'), reason: j.str('late_reason'));
}

class DisciplinePermission {
  const DisciplinePermission({this.fromDate, this.toDate, this.remarks});

  final DateTime? fromDate;
  final DateTime? toDate;
  final String? remarks;

  factory DisciplinePermission.fromJson(J j) =>
      DisciplinePermission(fromDate: j.date('from_date'), toDate: j.date('to_date'), remarks: j.str('remarks'));
}

class DisciplineData {
  const DisciplineData({
    this.call = 3,
    this.meeting = 5,
    this.review = 10,
    required this.thisMonth,
    this.months = const [],
    this.latePermissions = const [],
    this.disciplinePermissions = const [],
  });

  final int call;
  final int meeting;
  final int review;
  final MistakeMonth thisMonth;
  final List<MistakeMonth> months;
  final List<LatePermission> latePermissions;
  final List<DisciplinePermission> disciplinePermissions;

  /// Past months only (this month has its own card).
  List<MistakeMonth> get pastMonths => [for (final m in months) if (m.month != thisMonth.month) m];

  factory DisciplineData.fromJson(J j) {
    final t = j.obj('thresholds');
    return DisciplineData(
      call: t.integer('call') ?? 3,
      meeting: t.integer('meeting') ?? 5,
      review: t.integer('review') ?? 10,
      thisMonth: MistakeMonth.fromJson(j.obj('this_month')),
      months: j.listOf('months', MistakeMonth.fromJson),
      latePermissions: j.listOf('late_permissions', LatePermission.fromJson),
      disciplinePermissions: j.listOf('discipline_permissions', DisciplinePermission.fromJson),
    );
  }
}

// ---------------------------------------------------------------- homework

class HomeworkItem {
  const HomeworkItem({
    required this.id,
    this.date,
    this.dueDate,
    this.subject,
    this.title = '',
    this.description = '',
    this.isDue = false,
  });

  final String id;

  /// The day the homework was given.
  final DateTime? date;

  /// The day it must be done by (the server falls back to [date]).
  final DateTime? dueDate;
  final String? subject;
  final String title;
  final String description;

  /// Due today or later.
  final bool isDue;

  /// Whole days from [today] to the due date; negative once past.
  int? daysLeft(DateTime today) {
    final due = dueDate ?? date;
    if (due == null) return null;
    return DateTime(due.year, due.month, due.day).difference(DateTime(today.year, today.month, today.day)).inDays;
  }

  factory HomeworkItem.fromJson(J j) => HomeworkItem(
        id: j.str('id') ?? '',
        date: j.date('date'),
        dueDate: j.date('due_date'),
        subject: j.str('subject'),
        title: j.str('title') ?? '',
        description: j.str('description') ?? '',
        isDue: j.boolean('is_due'),
      );
}

class HomeworkData {
  const HomeworkData({this.month, this.months = const [], this.upcoming = const [], this.homework = const []});

  final String? month;
  final List<String> months;

  /// Not yet due, soonest first.
  final List<HomeworkItem> upcoming;

  /// Given in [month], newest first.
  final List<HomeworkItem> homework;

  factory HomeworkData.fromJson(J j) => HomeworkData(
        month: j.str('month'),
        months: j.strings('months'),
        upcoming: j.listOf('upcoming', HomeworkItem.fromJson),
        homework: j.listOf('homework', HomeworkItem.fromJson),
      );
}
