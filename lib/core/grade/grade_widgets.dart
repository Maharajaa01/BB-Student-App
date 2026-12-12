import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/context_ext.dart';
import 'grade.dart';

/// The top card of Attendance, Study, Tests and Behaviour: a donut in the
/// management's colour, the rating, where it sits on the five-step scale and
/// the academy's advice for that step.
class GradeSummaryCard extends StatelessWidget {
  const GradeSummaryCard({
    super.key,
    required this.area,
    required this.percentage,
    this.caption,
    this.details = const [],
    this.footer = const [],
    this.showTitle = true,
  });

  final GradeArea area;
  final double? percentage;

  /// Small text under the title, e.g. "Study, class work and home work".
  final String? caption;

  /// Shown beside the donut, under the rating (days present, streaks...).
  final List<Widget> details;

  /// Shown at the bottom of the card, under a divider (mini stats).
  final List<Widget> footer;

  /// Off where the page already names the area right above the card (the
  /// Academics section headers), so the name isn't said twice. Screen
  /// readers still hear it in the card's label.
  final bool showTitle;

  /// Screens narrower than this stack the donut above the rating.
  static const narrowBreakpoint = 420.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final grade = Grade.of(percentage);
    final b = Theme.of(context).brightness;
    final headline = grade == null ? null : area.headline(l, grade);
    final narrow = MediaQuery.sizeOf(context).width < narrowBreakpoint;

    Widget rating(CrossAxisAlignment align, TextAlign textAlign) => Column(
      crossAxisAlignment: align,
      children: [
        if (grade != null) ...[
          GradePill(grade: grade, label: area.label(l, grade)),
          if (headline != null) ...[
            const SizedBox(height: 6),
            Text(
              headline,
              textAlign: textAlign,
              style: context.text.titleSmall?.copyWith(color: grade.text(b)),
            ),
          ],
        ] else
          Text(l.gradeNoData, textAlign: textAlign, style: context.text.bodyMedium),
        if (details.isNotEmpty) ...[const SizedBox(height: 10), ...details],
      ],
    );

    return AppCard(
      semanticLabel: [area.title(l), Fmt.percent(percentage), if (grade != null) area.label(l, grade)].join(', '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showTitle) Text(area.title(l), style: context.text.titleMedium),
                    if (caption != null) Text(caption!, style: context.text.bodySmall),
                  ],
                ),
              ),
              IconButton(
                tooltip: l.gradeScaleButton,
                onPressed: () => showGradeScale(context, area: area, current: grade),
                icon: Icon(Icons.info_outline_rounded, color: context.appColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: Spacing.sm),
          if (narrow)
            // Donut on top, rating below and centred: side by side, a 128 ring
            // leaves the pill too little room and "Attention" breaks mid-word.
            Column(
              children: [
                GradeDonut(percentage: percentage, size: 128),
                const SizedBox(height: Spacing.md),
                rating(CrossAxisAlignment.center, TextAlign.center),
              ],
            )
          else
            Row(
              children: [
                GradeDonut(percentage: percentage, size: 128),
                const SizedBox(width: Spacing.md),
                Expanded(child: rating(CrossAxisAlignment.start, TextAlign.start)),
              ],
            ),
          const SizedBox(height: Spacing.md),
          GradeScaleBar(current: grade),
          if (grade != null) ...[
            const SizedBox(height: Spacing.md),
            _Advice(grade: grade, text: area.message(l, grade)),
          ],
          if (footer.isNotEmpty) ...[
            const SizedBox(height: Spacing.md),
            const Divider(),
            const SizedBox(height: Spacing.md),
            ...footer,
          ],
        ],
      ),
    );
  }
}

/// A ring chart of a 0–100 percentage, coloured by its [Grade].
class GradeDonut extends StatelessWidget {
  const GradeDonut({super.key, required this.percentage, this.size = 120, this.thickness});

  final double? percentage;
  final double size;
  final double? thickness;

  @override
  Widget build(BuildContext context) {
    final grade = Grade.of(percentage);
    final value = (percentage ?? 0).clamp(0, 100).toDouble();
    // The ring grows with the reader's text size (up to 130%) instead of the
    // figure being squeezed inside a fixed circle.
    final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3);
    final size = this.size * textScale;
    final ring = (thickness ?? this.size * 0.14) * textScale;
    // One figure size for every value, set by the ring, so "100%" is drawn as
    // large as "40%". Sized so the widest figure ("87.5%") fits the hole with
    // room to spare; scaleDown is only a guard and never enlarges.
    final figureSize = size * 0.29;
    final track = context.appColors.hairline;
    final sections = <PieChartSectionData>[
      if (grade != null && value > 0)
        PieChartSectionData(value: value, color: grade.color, radius: ring, showTitle: false),
      if (value < 100) PieChartSectionData(value: 100 - value, color: track, radius: ring, showTitle: false),
    ];
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PieChart(
              PieChartData(
                sections: sections,
                startDegreeOffset: -90,
                sectionsSpace: 0,
                centerSpaceRadius: size / 2 - ring,
                pieTouchData: PieTouchData(enabled: false),
                borderData: FlBorderData(show: false),
              ),
              duration: const Duration(milliseconds: 450),
            ),
            Center(
              child: Padding(
                padding: EdgeInsets.all(ring + 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    Fmt.percent(percentage),
                    maxLines: 1,
                    softWrap: false,
                    // Already scaled through the ring's size.
                    textScaler: TextScaler.noScaling,
                    style: context.text.headlineMedium?.copyWith(
                      fontSize: figureSize,
                      height: 1.0,
                      color: grade?.text(Theme.of(context).brightness),
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Solid pill in the mode's colour: "🏆 Winning Mode".
class GradePill extends StatelessWidget {
  const GradePill({super.key, required this.grade, required this.label, this.dense = false});

  final Grade grade;
  final String label;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 10 : 12, vertical: dense ? 4 : 6),
      decoration: BoxDecoration(color: grade.color, borderRadius: BorderRadius.circular(100)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Text(grade.emoji, style: TextStyle(fontSize: dense ? 13 : 16, height: 1.1)),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: (dense ? context.text.labelMedium : context.text.labelLarge)?.copyWith(
                color: grade.onColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The five steps, high to low (green to red), with the child's step raised and marked.
class GradeScaleBar extends StatelessWidget {
  const GradeScaleBar({super.key, required this.current});

  final Grade? current;

  static const _short = {
    Grade.critical: '≤60',
    Grade.needsImprovement: '61–70',
    Grade.good: '71–80',
    Grade.veryGood: '81–90',
    Grade.excellent: '91+',
  };

  @override
  Widget build(BuildContext context) {
    const steps = Grade.values; // high -> low: green, blue, yellow, orange, red
    return ExcludeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: _Step(grade: steps[i], label: _short[steps[i]]!, active: steps[i] == current),
            ),
          ],
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.grade, required this.label, required this.active});

  final Grade grade;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 16, child: active ? Icon(Icons.arrow_drop_down_rounded, size: 22, color: grade.color) : null),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: active ? 12 : 8,
          decoration: BoxDecoration(
            color: active ? grade.color : grade.color.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(100),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          style: context.text.labelSmall?.copyWith(
            color: active ? grade.text(Theme.of(context).brightness) : context.appColors.textSecondary,
            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
          ),
          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.1),
        ),
      ],
    );
  }
}

class _Advice extends StatelessWidget {
  const _Advice({required this.grade, required this.text});

  final Grade grade;
  final String text;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
      decoration: BoxDecoration(
        color: grade.tint(b),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: grade.color, width: 4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(grade.icon, color: grade.text(b), size: 22),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: context.text.bodyMedium)),
        ],
      ),
    );
  }
}

/// The management's sheet for [area]: all five steps with their advice,
/// the child's step marked.
Future<void> showGradeScale(BuildContext context, {required GradeArea area, Grade? current}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final l = ctx.l10n;
      final b = Theme.of(ctx).brightness;
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.85),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg + MediaQuery.paddingOf(ctx).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.gradeScaleTitle(area.title(l)), style: ctx.text.titleLarge),
              const SizedBox(height: Spacing.md),
              for (final g in Grade.values) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: g == current ? g.tint(b) : null,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: g == current ? g.color : g.color.withValues(alpha: 0.4),
                      width: g == current ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(color: g.color, shape: BoxShape.circle),
                        child: FittedBox(
                          child: Text(
                            l.gradeRange(g.name).replaceAll(' to ', '\nto\n'),
                            textAlign: TextAlign.center,
                            style: ctx.text.titleSmall?.copyWith(
                              color: g.onColor,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                GradePill(grade: g, label: area.label(l, g), dense: true),
                                if (g == current)
                                  Text(
                                    '◀ ${l.gradeYourChild}',
                                    style: ctx.text.labelMedium?.copyWith(
                                      color: g.text(b),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                            if (area.headline(l, g) case final h?) ...[
                              const SizedBox(height: 6),
                              Text(h, style: ctx.text.titleSmall?.copyWith(color: g.text(b))),
                            ],
                            const SizedBox(height: 6),
                            Text(area.message(l, g), style: ctx.text.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Spacing.sm),
              ],
              const SizedBox(height: Spacing.sm),
              Text(l.gradeScaleFooter, textAlign: TextAlign.center, style: ctx.text.labelMedium),
            ],
          ),
        ),
      );
    },
  );
}
