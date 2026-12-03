import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The academy management's five-step rating, shared by Attendance, Study,
/// Tests and Discipline (see assets/images/given_by_management).
///
///   100%        Excellent           green
///   91% – 99%   Very Good           blue
///   76% – 90%   Good                yellow
///   51% – 75%   Needs Improvement   orange
///   Below 50%   Attention Required  red
enum Grade {
  excellent(Color(0xFF1E9B34), Icons.emoji_events_rounded),
  veryGood(Color(0xFF1A5FD0), Icons.trending_up_rounded),
  good(Color(0xFFF2B300), Icons.fact_check_rounded),
  needsImprovement(Color(0xFFF06A0F), Icons.menu_book_rounded),
  critical(Color(0xFFD72222), Icons.warning_amber_rounded);

  const Grade(this.color, this.icon);

  /// The management's colour for this step.
  final Color color;
  final IconData icon;

  /// Grade for a 0–100 percentage, or null when there is nothing to rate.
  ///
  /// Decimals fall to the band they exceed: 90.5% is past "76–90" so it is
  /// Very Good; only a full 100% is Excellent.
  static Grade? of(double? percentage) {
    if (percentage == null) return null;
    if (percentage >= 100) return Grade.excellent;
    if (percentage > 90) return Grade.veryGood;
    if (percentage > 75) return Grade.good;
    if (percentage > 50) return Grade.needsImprovement;
    return Grade.critical;
  }

  /// Text colour on a solid [color] fill (the yellow needs dark text).
  Color get onColor => this == Grade.good ? const Color(0xFF3D2B00) : Colors.white;

  /// Readable text in this colour on a light or dark surface.
  Color text(Brightness b) => b == Brightness.dark
      ? Color.lerp(color, Colors.white, 0.35)!
      : (this == Grade.good ? const Color(0xFF8A6100) : Color.lerp(color, Colors.black, 0.15)!);

  /// Light tint behind the feedback text.
  Color tint(Brightness b) => color.withValues(alpha: b == Brightness.dark ? 0.18 : 0.10);
}

/// Which of the management's four feedback sheets a page uses.
enum GradeArea {
  attendance,
  study,
  tests,
  discipline;

  String title(AppLocalizations l) => switch (this) {
        GradeArea.attendance => l.attendanceFeedbackTitle,
        GradeArea.study => l.studyFeedbackTitle,
        GradeArea.tests => l.testsFeedbackTitle,
        GradeArea.discipline => l.disciplineFeedbackTitle,
      };

  /// "Excellent!", ... The red step reads "Critical" on the attendance and
  /// discipline sheets and "Immediate" on the study and test sheets.
  String label(AppLocalizations l, Grade g) {
    if (g == Grade.critical && (this == GradeArea.study || this == GradeArea.tests)) return l.gradeLabelUrgent;
    return l.gradeLabel(g.name);
  }

  /// The discipline sheet has a second headline under the label.
  String? headline(AppLocalizations l, Grade g) =>
      this == GradeArea.discipline ? l.disciplineHeadline(g.name) : null;

  String message(AppLocalizations l, Grade g) => switch (this) {
        GradeArea.attendance => l.feedbackAttendance(g.name),
        GradeArea.study => l.feedbackStudy(g.name),
        GradeArea.tests => l.feedbackTests(g.name),
        GradeArea.discipline => l.feedbackDiscipline(g.name),
      };
}
