import '../../../core/utils/json.dart';

/// A first-rank student shown to every parent of the batch: name and photo only.
class RankTopper {
  const RankTopper({
    required this.id,
    this.name,
    this.gender,
    this.percentage,
    this.tests = 0,
    this.isMyChild = false,
    this.photo,
  });

  final String id;
  final String? name;

  /// "Boys" or "Girls".
  final String? gender;
  final double? percentage;
  final int tests;
  final bool isMyChild;

  /// Server-relative URL of the protected photo, or null.
  final String? photo;

  bool get isGirl => const {'girls', 'girl', 'female', 'f'}.contains(gender?.trim().toLowerCase());

  static RankTopper? tryParse(J? j) {
    final id = j?.str('student');
    if (j == null || id == null) return null;
    return RankTopper(
      id: id,
      name: j.str('student_name'),
      gender: j.str('gender'),
      percentage: j.dbl('percentage'),
      tests: j.integer('tests') ?? 0,
      isMyChild: j.boolean('is_my_child'),
      photo: j.str('photo'),
    );
  }
}

/// The selected child's own standing.
class MyRank {
  const MyRank({
    required this.rank,
    required this.outOf,
    this.percentage,
    this.tests = 0,
    this.marksObtained,
    this.totalMarks,
    this.genderRank,
    this.genderOutOf,
    this.behindTopper,
    this.nextRank,
    this.behindNextRank,
  });

  final int rank;
  final int outOf;
  final double? percentage;
  final int tests;
  final double? marksObtained;
  final double? totalMarks;
  final int? genderRank;
  final int? genderOutOf;
  final double? behindTopper;
  final int? nextRank;
  final double? behindNextRank;

  bool get isFirst => rank == 1;

  static MyRank? tryParse(J? j) {
    final rank = j?.integer('rank');
    if (j == null || rank == null) return null;
    return MyRank(
      rank: rank,
      outOf: j.integer('out_of') ?? 0,
      percentage: j.dbl('percentage'),
      tests: j.integer('tests') ?? 0,
      marksObtained: j.dbl('marks_obtained'),
      totalMarks: j.dbl('total_marks'),
      genderRank: j.integer('gender_rank'),
      genderOutOf: j.integer('gender_out_of'),
      behindTopper: j.dbl('behind_topper'),
      nextRank: j.integer('next_rank'),
      behindNextRank: j.dbl('behind_next_rank'),
    );
  }
}

/// toppers.get_rank
class RankData {
  const RankData({
    this.period = 'month',
    this.month,
    this.months = const [],
    this.standard,
    this.batch,
    this.testsHeld = 0,
    this.minTests = 0,
    this.mine,
    this.notRankedReason,
    this.topper,
    this.topBoy,
    this.topGirl,
  });

  final String period;
  final String? month;
  final List<String> months;
  final String? standard;
  final String? batch;
  final int testsHeld;
  final int minTests;
  final MyRank? mine;
  final String? notRankedReason;
  final RankTopper? topper;
  final RankTopper? topBoy;
  final RankTopper? topGirl;

  factory RankData.fromJson(J j) {
    final group = j.obj('group');
    final byGender = j.obj('toppers_by_gender');
    return RankData(
      period: j.str('period') ?? 'month',
      month: j.str('month'),
      months: j.strings('months'),
      standard: group.str('standard'),
      batch: group.str('batch'),
      testsHeld: j.integer('tests_held') ?? 0,
      minTests: j.integer('min_tests_to_rank') ?? 0,
      mine: MyRank.tryParse(j.objOrNull('my_rank')),
      notRankedReason: j.str('not_ranked_reason'),
      topper: RankTopper.tryParse(j.objOrNull('topper')),
      topBoy: RankTopper.tryParse(byGender.objOrNull('boys')),
      topGirl: RankTopper.tryParse(byGender.objOrNull('girls')),
    );
  }
}
