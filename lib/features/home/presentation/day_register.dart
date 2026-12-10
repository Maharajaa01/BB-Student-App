import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/grade/grade.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/animations/entrance.dart';
import '../../../design/components/press_scale.dart';
import '../../../design/components/progress_ring.dart';
import '../data/dashboard_models.dart';

/// One card of the day: what it is, the figure, and a sentence about it.
class RegisterEntry {
  const RegisterEntry({
    required this.label,
    required this.figure,
    required this.icon,
    required this.hue,
    this.urgent = false,
    this.note,
    this.caption,
    this.mark,
    this.figureColor,
    this.ratio,
    this.ratioColor,
    this.onTap,
  });

  final String label;
  final String figure;
  final String? note;

  /// A word or two over the figure saying what it is ("Next due").
  final String? caption;

  /// The area's icon and colour (attendance blue, tests purple, ...).
  final IconData icon;
  final Color hue;

  /// Needs the parent's attention: shown first, as an alert.
  final bool urgent;

  /// Status colour when something about this entry needs attention: the
  /// edge of an urgent card, or the outline of a routine one. The icon keeps
  /// the area's [hue], so a fee alert (green icon, red edge) never looks like
  /// a discipline alert (orange icon, orange edge).
  final Color? mark;
  final Color? figureColor;

  /// 0–1, drawn as a [ProgressRing] round the icon (e.g. days attended).
  final double? ratio;
  final Color? ratioColor;
  final VoidCallback? onTap;
}

/// The day at the academy: anything needing attention first, as bright alert
/// cards, then [between] (Home's section shortcuts), then the rest as a bento
/// of coloured tiles. [entries] arrive most urgent first.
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
    final p = context.palette;
    final urgent = entries.where((e) => e.urgent).toList();
    final routine = entries.where((e) => !e.urgent).toList();
    // Stagger: each heading, then its cards one after another.
    var next = firstIndex;
    int take([int n = 1]) => (next += n) - n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (urgent.isNotEmpty) ...[
          Entrance(
            index: take(),
            child: SectionHeading(l.needsAttention, count: urgent.length, countColor: p.red),
          ),
          for (var i = 0; i < urgent.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Entrance(
              index: take(),
              offset: 10,
              child: _AlertCard(entry: urgent[i]),
            ),
          ],
        ],
        if (between != null) Entrance(index: take(), child: between!),
        if (routine.isNotEmpty) ...[
          Entrance(index: take(), child: SectionHeading(l.todayOverview)),
          _Bento(entries: routine, firstIndex: take(routine.length)),
        ],
      ],
    );
  }
}

/// A section title, with how many items it holds when that matters
/// (the number of things needing attention).
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key, this.count, this.countColor});

  final String text;
  final int? count;
  final Color? countColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, Spacing.lg, 2, Spacing.sm + 2),
      child: Row(
        children: [
          Flexible(
            child: Semantics(header: true, child: Text(text, style: context.text.titleLarge)),
          ),
          if (count != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: countColor ?? p.primary,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
              child: Text(
                '$count',
                style: context.text.labelMedium?.copyWith(
                  color: p.isDark ? p.onPrimary : Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Something to act on: a card washed in the alert's colour, with the area's
/// icon, the figure in the alert's ink, and the teacher's red-pen stroke
/// down the margin.
class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.entry});

  final RegisterEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final p = context.palette;
    final tone = e.mark ?? e.hue;
    final shape = BorderRadius.circular(Radii.lg);
    return _Tappable(
      entry: e,
      shape: shape,
      child: Container(
        // The edge stripe follows the rounded corners.
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: shape,
          color: Color.alphaBlend(tone.withValues(alpha: p.isDark ? 0.16 : 0.07), p.surface),
          border: Border.all(color: tone.withValues(alpha: 0.3)),
        ),
        child: Stack(
          children: [
            Positioned(left: 0, top: 0, bottom: 0, child: Container(width: 5, color: tone)),
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 14, 8, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SolidBadge(icon: e.icon, hue: e.hue, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              child: Text(
                                e.label,
                                style: context.text.titleSmall,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 140),
                              child: _Figure(text: e.figure, color: e.figureColor ?? p.ink(tone), align: TextAlign.end),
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
                    padding: const EdgeInsets.only(top: 8),
                    child: Icon(Icons.chevron_right_rounded, size: 20, color: p.ink(tone)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The routine cards as a bento: the first (attendance) wide and featured,
/// the rest two to a row, a last odd one wide again.
class _Bento extends StatelessWidget {
  const _Bento({required this.entries, required this.firstIndex});

  final List<RegisterEntry> entries;

  /// Stagger position of the first tile.
  final int firstIndex;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    var i = 0;
    Widget tile(int n, {required bool wide}) => Entrance(
      index: firstIndex + n,
      offset: 10,
      child: _Tile(entry: entries[n], wide: wide),
    );

    rows.add(tile(i++, wide: true));
    while (i < entries.length) {
      if (i + 1 < entries.length) {
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile(i, wide: false)),
                const SizedBox(width: 12),
                Expanded(child: tile(i + 1, wide: false)),
              ],
            ),
          ),
        );
        i += 2;
      } else {
        rows.add(tile(i++, wide: true));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var r = 0; r < rows.length; r++) ...[if (r > 0) const SizedBox(height: 12), rows[r]],
      ],
    );
  }
}

/// One bento tile on a light wash of its area's colour. The colour does the
/// work in the ring, the icon and the figure; the surface stays quiet.
class _Tile extends StatelessWidget {
  const _Tile({required this.entry, required this.wide});

  final RegisterEntry entry;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final p = context.palette;
    final shape = BorderRadius.circular(Radii.lg);
    final note = e.note != null && e.note!.isNotEmpty
        ? Text(e.note!, style: context.text.bodySmall, maxLines: wide ? 3 : 4, overflow: TextOverflow.ellipsis)
        : null;
    final figure = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (e.caption != null)
          Text(
            e.caption!,
            style: context.text.labelSmall?.copyWith(color: p.ink(e.hue), fontWeight: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        _Figure(text: e.figure, color: e.figureColor ?? p.ink(e.hue), size: wide ? 30 : 26),
      ],
    );
    final label = Text(e.label, style: context.text.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis);

    final Widget body;
    if (wide) {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Leading(entry: e, size: 60),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label,
                const SizedBox(height: 2),
                figure,
                if (note != null) ...[const SizedBox(height: 4), note],
              ],
            ),
          ),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Leading(entry: e, size: 44),
          const SizedBox(height: 12),
          label,
          const SizedBox(height: 2),
          figure,
          if (note != null) ...[const SizedBox(height: 6), note],
        ],
      );
    }

    return _Tappable(
      entry: e,
      shape: shape,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: shape,
          color: Color.alphaBlend(e.hue.withValues(alpha: p.isDark ? 0.12 : 0.06), p.surface),
          border: Border.all(
            color: (e.mark ?? e.hue).withValues(alpha: e.mark != null ? 0.6 : 0.2),
            width: e.mark != null ? 1.5 : 1,
          ),
        ),
        child: Padding(padding: const EdgeInsets.fromLTRB(14, 14, 12, 14), child: body),
      ),
    );
  }
}

/// Press, hover and focus feedback for a card, and one semantics node for it.
class _Tappable extends StatelessWidget {
  const _Tappable({required this.entry, required this.shape, required this.child});

  final RegisterEntry entry;
  final BorderRadius shape;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final p = context.palette;
    return Semantics(
      button: e.onTap != null,
      label: [e.label, ?e.caption, e.figure, ?e.note].join('. '),
      excludeSemantics: true,
      child: PressScale(
        // Passthrough: the card takes the full width it is given, not its content's.
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            child,
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: e.onTap,
                  borderRadius: shape,
                  focusColor: e.hue.withValues(alpha: 0.18),
                  hoverColor: e.hue.withValues(alpha: 0.07),
                  splashColor: e.hue.withValues(alpha: 0.14),
                  highlightColor: p.tint(e.hue),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The area's icon in a solid square.
class _SolidBadge extends StatelessWidget {
  const _SolidBadge({required this.icon, required this.hue, required this.size});

  final IconData icon;
  final Color hue;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(size * 0.32), color: hue),
      child: Icon(icon, size: size * 0.52, color: p.isDark ? p.onPrimary : Colors.white),
    );
  }
}

/// The tile's icon: a ring filling to [RegisterEntry.ratio] round the icon
/// when there is one, the solid badge otherwise.
class _Leading extends StatelessWidget {
  const _Leading({required this.entry, required this.size});

  final RegisterEntry entry;
  final double size;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final p = context.palette;
    final ratio = e.ratio;
    if (ratio == null) return _SolidBadge(icon: e.icon, hue: e.hue, size: size);
    return ProgressRing(
      value: ratio,
      size: size,
      stroke: size >= 56 ? 6 : 4.5,
      color: e.ratioColor ?? e.hue,
      trackColor: e.hue.withValues(alpha: p.isDark ? 0.22 : 0.16),
      child: Icon(e.icon, size: size * 0.42, color: p.ink(e.hue)),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.text, this.color, this.align = TextAlign.start, this.size = 26});

  final String text;
  final Color? color;
  final TextAlign align;
  final double size;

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
          fontSize: size,
          height: 1.1,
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
  bool feesDueShownAbove = false,
}) {
  final urgent = <RegisterEntry>[];
  final routine = <RegisterEntry>[];
  final l = context.l10n;
  final p = context.palette;
  String sentences(Iterable<String?> parts) => parts.where((p) => p != null && p.trim().isNotEmpty).join(' ');

  // Fees
  final fees = d.fees;
  // When Home already shows the fees-due banner, the register does not repeat it.
  if (fees != null && !(feesDueShownAbove && fees.dueNow > 0)) {
    final entry = feesEntry(context, fees, onTap: openFees);
    (entry.urgent ? urgent : routine).add(entry);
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

/// The fees card. Its figure and sentence always tell the same story:
///   * due now: the amount due, red, as an alert, with the date it was due;
///   * nothing due but an instalment coming: the next amount under "Next
///     due", and its date (never "All paid" beside a coming due);
///   * nothing due and nothing coming: "All paid".
RegisterEntry feesEntry(BuildContext context, FeesCard fees, {VoidCallback? onTap}) {
  final l = context.l10n;
  final p = context.palette;
  final next = fees.nextDue;
  final upcoming = next != null && (next.amount ?? 0) > 0 && next.dueDate != null;

  if (fees.dueNow > 0) {
    return RegisterEntry(
      label: l.feesDue,
      figure: Fmt.money(fees.dueNow),
      // Fees are green, Discipline orange: the two alerts never share a colour.
      icon: Icons.account_balance_wallet_rounded,
      hue: p.green,
      urgent: true,
      figureColor: p.ink(p.red),
      mark: p.red,
      note: [
        if (fees.oldestDue?.dueDate != null) l.feesWasDueOn(_keep(Fmt.shortDate(fees.oldestDue!.dueDate))),
        if (fees.overdueMonths > 0) l.monthsOverdueNote(fees.overdueMonths),
        if (upcoming) l.nextDueOn(Fmt.money(next.amount), _keep(Fmt.shortDate(next.dueDate))),
      ].join(' '),
      onTap: onTap,
    );
  }
  if (upcoming) {
    return RegisterEntry(
      label: l.tabFees,
      caption: l.nextDue,
      figure: Fmt.money(next.amount),
      icon: Icons.account_balance_wallet_rounded,
      hue: p.green,
      note: l.feesNextDueNote(_keep(Fmt.shortDate(next.dueDate))),
      onTap: onTap,
    );
  }
  return RegisterEntry(
    label: l.tabFees,
    figure: l.allPaid,
    icon: Icons.account_balance_wallet_rounded,
    hue: p.green,
    figureColor: p.ink(p.green),
    note: l.feesAllPaidNote,
    onTap: onTap,
  );
}

/// Keeps "5 Jan" on one line.
String _keep(String s) => s.replaceAll(' ', ' ');
