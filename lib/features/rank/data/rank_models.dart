import '../../../core/utils/json.dart';

bool _girl(String? gender) => const {'girls', 'girl', 'female', 'f'}.contains(gender?.trim().toLowerCase());

/// A first-rank student shown to every parent of the batch: name, photo and points only.
class RankTopper {
  const RankTopper({
    required this.id,
    this.name,
    this.gender,
    this.points,
    this.percentage,
    this.tests = 0,
    this.isMyChild = false,
    this.photo,
  });

  final String id;
  final String? name;

  /// "Boys" or "Girls".
  final String? gender;

  /// VLP points for the period.
  final double? points;

  /// Test marks as a percentage (0 when no tests).
  final double? percentage;
  final int tests;
  final bool isMyChild;

  /// Server-relative URL of the protected photo, or null.
  final String? photo;

  bool get isGirl => _girl(gender);

  static RankTopper? tryParse(J? j) {
    final id = j?.str('student');
    if (j == null || id == null) return null;
    return RankTopper(
      id: id,
      name: j.str('student_name'),
      gender: j.str('gender'),
      points: j.dbl('points'),
      percentage: j.dbl('percentage'),
      tests: j.integer('tests') ?? 0,
      isMyChild: j.boolean('is_my_child'),
      photo: j.str('photo'),
    );
  }
}

/// How the child's VLP points were reached. Deductions arrive negative.
class RankBreakdown {
  const RankBreakdown({
    this.studyPoints = 0,
    this.excellent = 0,
    this.completed = 0,
    this.incomplete = 0,
    this.testMarks = 0,
    this.tests = 0,
    this.discipline = 0,
    this.disciplineInformed = 0,
    this.disciplinePoints = 0,
    this.critical = 0,
    this.criticalPoints = 0,
  });

  final double studyPoints;
  final int excellent;
  final int completed;
  final int incomplete;
  final double testMarks;
  final int tests;
  final int discipline;
  final int disciplineInformed;
  final double disciplinePoints;
  final int critical;
  final double criticalPoints;

  factory RankBreakdown.fromJson(J j) => RankBreakdown(
        studyPoints: j.dbl('study_points') ?? 0,
        excellent: j.integer('excellent') ?? 0,
        completed: j.integer('completed') ?? 0,
        incomplete: j.integer('incomplete') ?? 0,
        testMarks: j.dbl('test_marks') ?? 0,
        tests: j.integer('tests') ?? 0,
        discipline: j.integer('discipline') ?? 0,
        disciplineInformed: j.integer('discipline_parents_informed') ?? 0,
        disciplinePoints: j.dbl('discipline_points') ?? 0,
        critical: j.integer('critical') ?? 0,
        criticalPoints: j.dbl('critical_points') ?? 0,
      );
}

/// The selected child's own standing.
class MyRank {
  const MyRank({
    required this.rank,
    required this.outOf,
    this.points,
    this.breakdown,
    this.percentage,
    this.tests = 0,
    this.genderRank,
    this.genderOutOf,
    this.behindTopper,
    this.nextRank,
    this.behindNextRank,
    this.eligible = true,
    this.notEligibleReason,
  });

  final int rank;
  final int outOf;
  final double? points;
  final RankBreakdown? breakdown;
  final double? percentage;
  final int tests;
  final int? genderRank;
  final int? genderOutOf;

  /// Points behind the first-ranked student.
  final double? behindTopper;
  final int? nextRank;

  /// Points needed to draw level with the next rank up.
  final double? behindNextRank;

  /// False when a skipped test/study or other portions keep the child out of the winners.
  final bool eligible;
  final String? notEligibleReason;

  bool get isFirst => rank == 1;

  static MyRank? tryParse(J? j) {
    final rank = j?.integer('rank');
    if (j == null || rank == null) return null;
    final breakdown = j.objOrNull('breakdown');
    return MyRank(
      rank: rank,
      outOf: j.integer('out_of') ?? 0,
      points: j.dbl('points'),
      breakdown: breakdown == null ? null : RankBreakdown.fromJson(breakdown),
      percentage: j.dbl('percentage'),
      tests: j.integer('tests') ?? 0,
      genderRank: j.integer('gender_rank'),
      genderOutOf: j.integer('gender_out_of'),
      behindTopper: j.dbl('behind_topper'),
      nextRank: j.integer('next_rank'),
      behindNextRank: j.dbl('behind_next_rank'),
      eligible: j.boolean('eligible_for_winner', fallback: true),
      notEligibleReason: j.str('not_eligible_reason'),
    );
  }
}

/// A week the picker offers: its Monday (ISO) and a label like "1 Dec - 7 Dec".
class RankWeek {
  const RankWeek(this.week, this.label);

  final String week;
  final String label;
}

/// toppers.get_rank
class RankData {
  const RankData({
    this.period = 'week',
    this.week,
    this.showingLastWeek = false,
    this.month,
    this.weeks = const [],
    this.months = const [],
    this.fromDate,
    this.toDate,
    this.standard,
    this.batch,
    this.mine,
    this.notRankedReason,
    this.topper,
    this.topBoy,
    this.topGirl,
  });

  final String period;

  /// Monday of the week shown (ISO), for period "week".
  final String? week;

  /// Nothing is graded yet this week, so last week is shown instead.
  final bool showingLastWeek;
  final String? month;
  final List<RankWeek> weeks;
  final List<String> months;
  final DateTime? fromDate;
  final DateTime? toDate;
  final String? standard;
  final String? batch;
  final MyRank? mine;
  final String? notRankedReason;
  final RankTopper? topper;
  final RankTopper? topBoy;
  final RankTopper? topGirl;

  factory RankData.fromJson(J j) {
    final group = j.obj('group');
    final byGender = j.obj('toppers_by_gender');
    return RankData(
      period: j.str('period') ?? 'week',
      week: j.str('week'),
      showingLastWeek: j.boolean('showing_last_week'),
      month: j.str('month'),
      weeks: [
        for (final w in j.list('weeks'))
          if (w.str('week') != null) RankWeek(w.str('week')!, w.str('label') ?? w.str('week')!),
      ],
      months: j.strings('months'),
      fromDate: j.date('from_date'),
      toDate: j.date('to_date'),
      standard: group.str('standard'),
      batch: group.str('batch'),
      mine: MyRank.tryParse(j.objOrNull('my_rank')),
      notRankedReason: j.str('not_ranked_reason'),
      topper: RankTopper.tryParse(j.objOrNull('topper')),
      topBoy: RankTopper.tryParse(byGender.objOrNull('boys')),
      topGirl: RankTopper.tryParse(byGender.objOrNull('girls')),
    );
  }
}
