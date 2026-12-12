import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The academy's five performance modes, shared by Attendance, Study, Tests
/// and Discipline. The per-area advice still comes from the management's
/// feedback sheets (see assets/images/given_by_management).
///
///   91% – 100%    🏆 Winning Mode       dark green
///   81% – 90%     🔥 Hardworking Mode   bright blue
///   71% – 80%     📈 Improving Mode     golden yellow
///   61% – 70%     ⚠️ Distraction Mode   vibrant orange
///   60% & below   🚨 Danger Mode        vibrant red
///
/// The value names are kept from the earlier scale because the translations
/// select on them.
enum Grade {
  excellent(Color(0xFF137A33), Icons.emoji_events_rounded, '🏆'),
  veryGood(Color(0xFF1677F2), Icons.local_fire_department_rounded, '🔥'),
  good(Color(0xFFF5B000), Icons.trending_up_rounded, '📈'),
  needsImprovement(Color(0xFFF2650A), Icons.warning_amber_rounded, '⚠️'),
  critical(Color(0xFFE11D2A), Icons.notification_important_rounded, '🚨');

  const Grade(this.color, this.icon, this.emoji);

  /// The mode's colour.
  final Color color;
  final IconData icon;

  /// Shown before the mode's name: 🏆 Winning Mode.
  final String emoji;

  /// Mode for a 0–100 percentage, or null when there is nothing to rate.
  ///
  /// Decimals fall to the band they exceed: 90.5% is past "81–90" so it is
  /// Winning Mode, and 60.5% is past "60% & below" so it is Distraction Mode.
  static Grade? of(double? percentage) {
    if (percentage == null) return null;
    if (percentage > 90) return Grade.excellent;
    if (percentage > 80) return Grade.veryGood;
    if (percentage > 70) return Grade.good;
    if (percentage > 60) return Grade.needsImprovement;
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

  /// "Winning Mode", ... the same five names on every page, so parents
  /// learn them once.
  String label(AppLocalizations l, Grade g) => l.gradeLabel(g.name);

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
