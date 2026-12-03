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

  /// Status colour when something about this entry needs attention.
  final Color? mark;
  final Color? figureColor;

  /// 0–1, drawn as a ring (e.g. days attended).
  final double? ratio;
  final Color? ratioColor;
  final VoidCallback? onTap;
}

/// The day at the academy: anything needing attention first, as alerts,
/// then the rest as a grid of tiles. [entries] arrive most urgent first.
class DayRegister extends StatelessWidget {
  const DayRegister({super.key, required this.entries, this.firstIndex = 0});

  final List<RegisterEntry> entries;

  /// Stagger position of the first item, after what sits above.
  final int firstIndex;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final urgent = entries.where((e) => e.urgent).toList();
    final routine = entries.where((e) => !e.urgent).toList();
    var i = firstIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (urgent.isNotEmpty) ...[
          _Heading(l.needsAttention),
          for (final e in urgent) ...[
            Entrance(index: i++, child: _AlertTile(entry: e)),
            const SizedBox(height: 10),
          ],
        ],
        if (routine.isNotEmpty) ...[
          _Heading(l.todayOverview),
          Entrance(index: i++, child: _Grid(entries: routine)),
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
      padding: const EdgeInsets.fromLTRB(4, Spacing.md, 4, 10),
      child: Semantics(
        header: true,
        child: Text(text, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

/// Two tiles per row on phones; one per row when text is large or the screen narrow.
class _Grid extends StatelessWidget {
  const _Grid({required this.entries});

  final List<RegisterEntry> entries;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth / scale >= 300 ? 2 : 1;
        final rows = <Widget>[];
        for (var r = 0; r < entries.length; r += cols) {
          final slice = entries.sublist(r, (r + cols).clamp(0, entries.length));
          if (rows.isNotEmpty) rows.add(const SizedBox(height: 12));
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // A tile left alone on the last row takes the full width.
                  for (var c = 0; c < slice.length; c++) ...[
                    if (c > 0) const SizedBox(width: 12),
                    Expanded(child: _Tile(entry: slice[c])),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.entry});

  final RegisterEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final p = context.palette;
    return Semantics(
      button: e.onTap != null,
      label: [e.label, e.figure, ?e.note].join('. '),
      excludeSemantics: true,
      child: AppSurface(
        onTap: e.onTap,
        radius: Radii.card,
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        borderColor: e.mark?.withValues(alpha: 0.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconBadge(icon: e.icon, hue: e.hue, size: 38),
                const Spacer(),
                if (e.ratio != null)
                  ProgressRing(
                    value: e.ratio,
                    color: e.ratioColor ?? e.hue,
                    trackColor: p.tint(e.ratioColor ?? e.hue),
                    size: 38,
                    stroke: 5,
                  )
                else
                  Icon(Icons.arrow_outward_rounded, size: 18, color: p.textTertiary),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              e.label,
              style: context.text.labelMedium?.copyWith(color: p.textSecondary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            _Figure(text: e.figure, color: e.figureColor),
            if (e.note != null && e.note!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                e.note!,
                style: context.text.bodySmall?.copyWith(height: 1.35),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.entry});

  final RegisterEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final p = context.palette;
    final tone = e.mark ?? e.hue;
    return Semantics(
      button: e.onTap != null,
      label: [e.label, e.figure, ?e.note].join('. '),
      excludeSemantics: true,
      child: AppSurface(
        onTap: e.onTap,
        radius: Radii.card,
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
        color: Color.alphaBlend(tone.withValues(alpha: p.isDark ? 0.10 : 0.06), p.surface),
        borderColor: tone.withValues(alpha: p.isDark ? 0.45 : 0.35),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(icon: e.icon, hue: tone, size: 42, solid: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(e.label, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 140),
                        child: _Figure(text: e.figure, color: e.figureColor ?? p.ink(tone), align: TextAlign.end),
                      ),
                    ],
                  ),
                  if (e.note != null && e.note!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(e.note!, style: context.text.bodySmall?.copyWith(height: 1.35)),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Icon(Icons.chevron_right_rounded, size: 20, color: p.textTertiary),
            ),
          ],
        ),
      ),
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
          fontSize: 24,
          height: 1.15,
          letterSpacing: -0.3,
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
      icon: Icons.account_balance_wallet_rounded,
      hue: p.orange,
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
