import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/grade/grade.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/animations/entrance.dart';
import '../../../design/components/progress_ring.dart';
import '../../../design/components/surfaces.dart';
import '../data/dashboard_models.dart';

/// One line of the day: what it is, the figure, and a sentence about it.
class RegisterEntry {
  const RegisterEntry({
    required this.label,
    required this.figure,
    required this.icon,
    required this.hue,
    this.urgent = false,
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

  /// The area's icon and colour (attendance blue, tests purple, ...).
  final IconData icon;
  final Color hue;

  /// Needs the parent's attention: shown first, as an alert.
  final bool urgent;

  /// Status colour when something about this entry needs attention: the
  /// margin stroke of an urgent row. The icon keeps the area's [hue], so a
  /// fee alert (green icon, red stroke) never looks like a discipline alert
  /// (orange icon, orange stroke).
  final Color? mark;
  final Color? figureColor;

  /// 0–1, drawn as a [ProgressRing] round the icon (e.g. days attended).
  final double? ratio;
  final Color? ratioColor;
  final VoidCallback? onTap;
}

/// The day at the academy, as ruled rows on paper: anything needing
/// attention first (with a red-pen mark in the margin), then the rest.
/// [entries] arrive most urgent first.
class DayRegister extends StatelessWidget {
  const DayRegister({super.key, required this.entries, this.firstIndex = 0, this.between});

  final List<RegisterEntry> entries;

  /// Stagger position of the first item, after what sits above.
  final int firstIndex;

  /// Shown after the alerts and before the rest (Home's section shortcuts).
  final Widget? between;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final urgent = entries.where((e) => e.urgent).toList();
    final routine = entries.where((e) => !e.urgent).toList();
    // Stagger: each heading, then its rows one after another.
    var next = firstIndex;
    int take([int n = 1]) => (next += n) - n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (urgent.isNotEmpty) ...[
          Entrance(index: take(), child: _Heading(l.needsAttention)),
          _Panel(entries: urgent, urgent: true, firstIndex: take(urgent.length)),
        ],
        if (between != null) Entrance(index: take(), child: between!),
        if (routine.isNotEmpty) ...[
          Entrance(index: take(), child: _Heading(l.todayOverview)),
          _Panel(entries: routine, firstIndex: take(routine.length)),
        ],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, Spacing.lg, 2, Spacing.sm),
      child: Semantics(header: true, child: Text(text, style: context.text.titleLarge)),
    );
  }
}

/// One panel, one row per entry, ruled by hairlines.
class _Panel extends StatelessWidget {
  const _Panel({required this.entries, required this.firstIndex, this.urgent = false});

  final List<RegisterEntry> entries;
  final bool urgent;

  /// Stagger position of the first row.
  final int firstIndex;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppSurface(
      padding: EdgeInsets.zero,
      radius: Radii.card,
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: urgent ? 20 : 68, color: p.hairline),
            Entrance(
              index: firstIndex + i,
              offset: 8,
              child: _Row(entry: entries[i], urgent: urgent),
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.entry, required this.urgent});

  final RegisterEntry entry;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final p = context.palette;
    final tone = e.mark ?? e.hue;
    final row = Padding(
      padding: EdgeInsets.fromLTRB(urgent ? 20 : 14, 14, 10, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!urgent) ...[_Leading(entry: e), const SizedBox(width: 14)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          if (urgent) ...[Icon(e.icon, size: 18, color: p.ink(e.hue)), const SizedBox(width: 8)],
                          Flexible(
                            child: Text(
                              e.label,
                              style: context.text.titleSmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 150),
                      child: _Figure(
                        text: e.figure,
                        color: e.figureColor ?? (urgent ? p.ink(tone) : null),
                        align: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                if (e.note != null && e.note!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(e.note!, style: context.text.bodySmall, maxLines: 4, overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
          const SizedBox(width: 2),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(Icons.chevron_right_rounded, size: 20, color: p.textTertiary),
          ),
        ],
      ),
    );

    return Semantics(
      button: e.onTap != null,
      label: [e.label, e.figure, ?e.note].join('. '),
      excludeSemantics: true,
      child: InkWell(
        onTap: e.onTap,
        focusColor: p.tint(e.hue),
        child: urgent
            // The teacher's margin mark: a stroke in the alert's colour down the left edge.
            ? Stack(
                children: [
                  row,
                  Positioned(
                    left: 0,
                    top: 12,
                    bottom: 12,
                    child: Container(
                      width: 4,
                      decoration: BoxDecoration(
                        color: tone,
                        borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                      ),
                    ),
                  ),
                ],
              )
            : row,
      ),
    );
  }
}

/// The row's icon: a ring filling to [RegisterEntry.ratio] round the icon
/// when there is one, the plain badge otherwise. Both are 40 wide, so the
/// rules between rows line up.
class _Leading extends StatelessWidget {
  const _Leading({required this.entry});

  final RegisterEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final p = context.palette;
    final ratio = e.ratio;
    if (ratio == null) return IconBadge(icon: e.icon, hue: e.hue, size: 40);
    return ProgressRing(
      value: ratio,
      size: 40,
      stroke: 4,
      color: e.ratioColor ?? e.hue,
      trackColor: p.tint(e.hue),
      child: Icon(e.icon, size: 18, color: p.ink(e.hue)),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.text, this.color, this.align = TextAlign.start});

  final String text;
  final Color? color;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: align == TextAlign.end ? Alignment.centerRight : Alignment.centerLeft,
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(
          fontFamily: Fonts.display,
          fontWeight: FontWeight.w700,
          fontSize: 26,
          height: 1.0,
          color: color ?? context.palette.textPrimary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Builds the entries from the dashboard, most urgent first.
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
  final p = context.palette;
  String sentences(Iterable<String?> parts) => parts.where((p) => p != null && p.trim().isNotEmpty).join(' ');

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
      icon: Icons.account_balance_wallet_rounded,
      // Fees are green, Discipline orange: the two alerts never share a colour.
      hue: p.green,
      urgent: due,
      figureColor: due ? p.ink(p.red) : p.ink(p.green),
      mark: due ? p.red : null,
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
      icon: Icons.gavel_rounded,
      hue: p.orange,
      urgent: dis.needsAttention,
      figureColor: dis.needsAttention ? p.ink(p.orange) : null,
      mark: dis.needsAttention ? p.orange : null,
      note: l.disciplineNote(dis.mistakesThisMonth),
      onTap: openDiscipline,
    );
    (dis.needsAttention ? urgent : routine).add(entry);
  }

  // Attendance
  final att = d.attendance;
  final today = d.todayAttendance;
  if (att != null || today != null) {
    final bandColor = Grade.of(att?.percentage)?.color;
    routine.insert(
      0,
      RegisterEntry(
        label: l.attendance,
        figure: Fmt.percent(att?.percentage),
        icon: Icons.event_available_rounded,
        hue: p.blue,
        ratio: att?.percentage == null ? null : att!.percentage! / 100,
        ratioColor: bandColor,
        mark: today == 'Absent' ? p.red : null,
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
      icon: Icons.edit_note_rounded,
      hue: p.purple,
      figureColor: test?.result == 'Fail' ? p.ink(p.red) : null,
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
        icon: Icons.emoji_emotions_rounded,
        hue: p.green,
        ratio: beh.goodPercentage == null ? null : beh.goodPercentage! / 100,
        note: l.remarksFromTeachers(beh.remarks ?? 0),
        onTap: openBehaviour,
      ),
    );
  }

  return [...urgent, ...routine];
}

/// Keeps "5 Jan" on one line.
String _keep(String s) => s.replaceAll(' ', ' ');
