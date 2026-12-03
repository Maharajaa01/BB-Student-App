import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/context_ext.dart';
import '../data/dashboard_models.dart';

/// One line of the register: what it is, the figure, and a sentence about it.
class RegisterEntry {
  const RegisterEntry({
    required this.label,
    required this.figure,
    this.note,
    this.mark,
    this.figureColor,
    this.ratio,
    this.ratioColor,
    this.onTap,
  });

  final String label;
  final String figure;
  final String? note;

  /// Status colour for the left margin mark; null when nothing needs attention.
  final Color? mark;
  final Color? figureColor;

  /// 0–1, drawn as a thin rule under the label (e.g. days attended).
  final double? ratio;
  final Color? ratioColor;
  final VoidCallback? onTap;
}

/// The day at the academy, read like a register: one ruled sheet, labels on the
/// left, figures on the right, anything needing the parent's attention first.
class DayRegister extends StatelessWidget {
  const DayRegister({super.key, required this.entries});

  final List<RegisterEntry> entries;

  static const radius = 20.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: colors.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, indent: Spacing.md + 3, color: colors.hairline),
            _RegisterRow(entry: entries[i]),
          ],
        ],
      ),
    );
  }
}

class _RegisterRow extends StatelessWidget {
  const _RegisterRow({required this.entry});

  final RegisterEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final text = context.text;
    final secondary = context.appColors.textSecondary;
    return Semantics(
      button: e.onTap != null,
      label: [e.label, e.figure, ?e.note].join('. '),
      excludeSemantics: true,
      child: InkWell(
        onTap: e.onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The margin mark: the only place status colour appears on the row edge.
              Container(width: 3, color: e.mark ?? Colors.transparent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Spacing.md, 14, Spacing.sm, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Expanded(
                            child: Text(e.label, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: Spacing.sm),
                          Text(
                            e.figure,
                            style: TextStyle(
                              fontFamily: Fonts.display,
                              fontWeight: FontWeight.w700,
                              fontSize: 22,
                              height: 1.1,
                              color: e.figureColor ?? text.titleSmall?.color,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      if (e.ratio != null) ...[
                        const SizedBox(height: Spacing.sm),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: e.ratio!.clamp(0, 1),
                            minHeight: 4,
                            color: e.ratioColor ?? BrandColors.success,
                            backgroundColor: context.appColors.hairline,
                          ),
                        ),
                      ],
                      if (e.note != null) ...[
                        const SizedBox(height: 6),
                        Text(e.note!, style: text.bodySmall?.copyWith(color: secondary, height: 1.35)),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: Spacing.sm),
                child: Icon(Icons.chevron_right_rounded, size: 20, color: secondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Builds the register rows from the dashboard, most urgent first.
List<RegisterEntry> registerEntries(
  BuildContext context,
  Dashboard d, {
  required String Function(String status) attendanceStatus,
  required String Function(String result) testResult,
  required VoidCallback openFees,
  required VoidCallback openAttendance,
  required VoidCallback openTests,
  required VoidCallback openBehaviour,
  required VoidCallback openDiscipline,
}) {
  final l = context.l10n;
  String sentences(Iterable<String?> parts) =>
      parts.where((p) => p != null && p.trim().isNotEmpty).join(' ');

  final urgent = <RegisterEntry>[];
  final routine = <RegisterEntry>[];

  // Fees
  final fees = d.fees;
  if (fees != null) {
    final due = fees.dueNow > 0;
    final next = fees.nextDue;
    final entry = RegisterEntry(
      label: due ? l.feesDue : l.tabFees,
      figure: due ? Fmt.money(fees.dueNow) : l.allPaid,
      figureColor: due ? BrandColors.danger : BrandColors.success,
      mark: due ? BrandColors.danger : null,
      note: sentences([
        if (fees.overdueMonths > 0) l.monthsOverdueNote(fees.overdueMonths),
        if (next?.amount != null && next?.dueDate != null)
          l.nextDueOn(Fmt.money(next!.amount), _keep(Fmt.shortDate(next.dueDate))),
      ]),
      onTap: openFees,
    );
    (due ? urgent : routine).add(entry);
  }

  // Discipline: only when there is something to say.
  final dis = d.discipline;
  if (dis.mistakesThisMonth > 0) {
    final entry = RegisterEntry(
      label: l.discipline,
      figure: '${dis.mistakesThisMonth}',
      figureColor: dis.needsAttention ? BrandColors.warning : null,
      mark: dis.needsAttention ? BrandColors.warning : null,
      note: l.disciplineNote(dis.mistakesThisMonth),
      onTap: openDiscipline,
    );
    (dis.needsAttention ? urgent : routine).add(entry);
  }

  // Attendance
  final att = d.attendance;
  final today = d.todayAttendance;
  if (att != null || today != null) {
    final band = att?.band;
    final bandColor = band == null ? null : bandStyle(band.key).color;
    routine.insert(
      0,
      RegisterEntry(
        label: l.attendance,
        figure: Fmt.percent(att?.percentage),
        ratio: att?.percentage == null ? null : att!.percentage! / 100,
        ratioColor: bandColor,
        mark: today == 'Absent' ? BrandColors.danger : null,
        note: sentences([
          if (today != null) l.statusToday(attendanceStatus(today)),
          d.todayRemarks,
          if (att?.workingDays != null) l.daysOfTotal(att!.present ?? 0, att.workingDays!),
        ]),
        onTap: openAttendance,
      ),
    );
  }

  // Latest test
  final test = d.latestTest;
  routine.add(
    RegisterEntry(
      label: test?.subject == null ? l.latestTest : l.subjectTest(test!.subject!),
      figure: test?.marks ?? (test?.result == null ? '–' : testResult(test!.result!)),
      figureColor: test?.result == 'Fail' ? BrandColors.danger : null,
      note: test == null
          ? l.noTestsYet
          : sentences([
              if (test.result != null && test.marks != null) '${testResult(test.result!)}.',
              if (test.date != null) '${_keep(Fmt.date(test.date))}.',
            ]),
      onTap: openTests,
    ),
  );

  // Behaviour
  final beh = d.behaviour;
  if (beh != null) {
    routine.add(
      RegisterEntry(
        label: l.behaviour,
        figure: Fmt.percent(beh.goodPercentage),
        note: l.remarksFromTeachers(beh.remarks ?? 0),
        onTap: openBehaviour,
      ),
    );
  }

  return [...urgent, ...routine];
}

/// Keeps "5 Jan" on one line.
String _keep(String s) => s.replaceAll(' ', '\u00A0');
