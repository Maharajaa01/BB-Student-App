import 'package:cached_network_image/cached_network_image.dart';
import 'package:cached_network_image_platform_interface/cached_network_image_platform_interface.dart'
    show ImageRenderMethodForWeb;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/interceptors.dart';
import '../../../core/data/child.dart';
import '../../../core/data/providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ist.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/month_picker.dart';
import '../../../core/widgets/states.dart';
import '../../../design/animations/entrance.dart';
import '../../../design/components/highlight.dart';
import '../../../design/components/surfaces.dart';
import '../../home/application/children.dart';
import '../application/rank_providers.dart';
import '../data/rank_models.dart';

/// Class rank and the class toppers, for friendly competition.
///
/// The child's rank in their standard and batch sits in the one ink hero band
/// of the screen, with the yellow highlighter on the rank. Below: how close the
/// next rank is, the first-rank student and the top boy or girl (matching the child).
class RankScreen extends ConsumerStatefulWidget {
  const RankScreen({super.key, this.initialPeriod = RankPeriod.week, this.initialMonth});

  final RankPeriod initialPeriod;
  final String? initialMonth;

  @override
  ConsumerState<RankScreen> createState() => _RankScreenState();
}

class _RankScreenState extends ConsumerState<RankScreen> {
  late RankPeriod _period = widget.initialPeriod;
  late String _month = widget.initialMonth ?? Ist.currentMonthKey();

  /// Monday of the picked week; null = this week (the server may show last week).
  String? _week;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final child = ref.watch(selectedChildProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.classRank)),
      body: child == null
          ? const SizedBox.shrink()
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: Spacing.maxContentWidth),
                child: _body(context, child),
              ),
            ),
    );
  }

  RankArg _arg(Child child) =>
      (student: child.id, period: _period, key: _period == RankPeriod.week ? _week : _month);

  Widget _body(BuildContext context, Child child) {
    final l = context.l10n;
    final arg = _arg(child);
    final value = ref.watch(rankProvider(arg));
    final data = value.value?.data;
    return CachedBody<RankData>(
      value: value,
      onRefresh: () => ref.read(rankProvider(arg).notifier).refresh(),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ChildSwitcher(),
          SegmentedButton<RankPeriod>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: RankPeriod.week, label: Text(l.rankThisWeek)),
              ButtonSegment(value: RankPeriod.month, label: Text(l.rankThisMonth)),
            ],
            selected: {_period},
            onSelectionChanged: (s) {
              HapticFeedback.selectionClick();
              setState(() => _period = s.first);
            },
          ),
          const SizedBox(height: Spacing.sm),
          if (_period == RankPeriod.month)
            MonthPicker(
              months: data?.months ?? const [],
              selected: _month,
              onChanged: (m) => setState(() => _month = m),
            )
          else
            _WeekPicker(
              weeks: data?.weeks ?? const [],
              // The week the server actually showed (last week early on a Monday).
              selected: _week ?? data?.week,
              onChanged: (w) => setState(() => _week = w),
            ),
          const SizedBox(height: Spacing.sm),
        ],
      ),
      builder: (context, d) {
        final mine = d.mine;
        final firstName = rankName(child.displayName).split(' ').first;
        final tag = _cacheTag(d);
        final g = child.gender?.trim() ?? '';
        final bool? childGirl = g.isEmpty ? null : isGirl(g);
        return staggered([
          if (d.showingLastWeek) ...[
            _NoteCard(icon: Icons.history_rounded, text: l.rankShowingLastWeek),
            const SizedBox(height: Spacing.md),
          ],
          _RankHero(child: child, data: d),
          if (mine != null && !mine.eligible) ...[
            const SizedBox(height: Spacing.md),
            _NoteCard(
              icon: Icons.block_rounded,
              title: l.rankNotEligibleTitle,
              text: mine.notEligibleReason ?? '',
              warning: true,
            ),
          ],
          if (mine != null) ...[
            const SizedBox(height: Spacing.md),
            _GoalCard(rank: mine, childName: firstName),
            if (mine.breakdown != null) ...[
              const SizedBox(height: Spacing.md),
              _BreakdownCard(rank: mine, breakdown: mine.breakdown!, childName: firstName),
            ],
          ],
          SectionHeader(l.rankToppers),
          if (d.topper == null)
            EmptyState(message: l.rankNoToppers, icon: Icons.emoji_events_outlined)
          else ...[
            _FirstRankCard(topper: d.topper!, cacheTag: tag),
            // Show only the topper of the child's own gender (boys see Top boy,
            // girls see Top girl); both when the gender is unknown.
            if (childGirl == null && (d.topBoy != null || d.topGirl != null)) ...[
              const SizedBox(height: Spacing.md),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _GenderTopperCard(topper: d.topBoy, label: l.rankTopBoy, girl: false, cacheTag: tag),
                    ),
                    const SizedBox(width: Spacing.md),
                    Expanded(
                      child: _GenderTopperCard(topper: d.topGirl, label: l.rankTopGirl, girl: true, cacheTag: tag),
                    ),
                  ],
                ),
              ),
            ] else if (childGirl == false && d.topBoy != null) ...[
              const SizedBox(height: Spacing.md),
              _GenderTopperCard(topper: d.topBoy, label: l.rankTopBoy, girl: false, cacheTag: tag),
            ] else if (childGirl == true && d.topGirl != null) ...[
              const SizedBox(height: Spacing.md),
              _GenderTopperCard(topper: d.topGirl, label: l.rankTopGirl, girl: true, cacheTag: tag),
            ],
          ],
          const SizedBox(height: Spacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, size: 16, color: context.palette.textTertiary),
              const SizedBox(width: 6),
              Expanded(child: Text(l.rankHowItWorks, style: context.text.bodySmall)),
            ],
          ),
        ]);
      },
    );
  }

  /// Toppers change with the period, so their photos are cached per period.
  String _cacheTag(RankData d) => d.period == 'week' ? 'w${d.week}' : 'm${d.month}';
}

/// Previous / next week with the week's dates; tapping the dates lists the
/// recent weeks. Same look as [MonthPicker].
class _WeekPicker extends StatelessWidget {
  const _WeekPicker({required this.weeks, required this.selected, required this.onChanged});

  final List<RankWeek> weeks;
  final String? selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final index = weeks.indexWhere((w) => w.week == selected);
    final current = index >= 0 ? weeks[index] : null;
    final older = index >= 0 && index < weeks.length - 1 ? weeks[index + 1] : null;
    final newer = index > 0 ? weeks[index - 1] : null;
    final label = current?.label ?? l.rankThisWeek;
    return Row(
      children: [
        IconButton(
          tooltip: l.rankPreviousWeek,
          onPressed: older == null ? null : () => onChanged(older.week),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Semantics(
            button: true,
            label: l.rankChooseWeek(label),
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: weeks.isEmpty ? null : () => _openSheet(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(child: Text(label, style: context.text.titleMedium, overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: 4),
                    const Icon(Icons.expand_more_rounded, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: l.rankNextWeek,
          onPressed: newer == null ? null : () => onChanged(newer.week),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.6),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final w in weeks)
                ListTile(
                  title: Text(w.label),
                  trailing: w.week == selected ? const Icon(Icons.check_rounded) : null,
                  selected: w.week == selected,
                  onTap: () => Navigator.of(ctx).pop(w.week),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && picked != selected) onChanged(picked);
  }
}

/// A quiet one-line notice (last week shown, not eligible to win).
class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.icon, required this.text, this.title, this.warning = false});

  final IconData icon;
  final String text;
  final String? title;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hue = warning ? p.orange : p.blue;
    return AppCard(
      color: Color.alphaBlend(p.tint(hue), p.surface),
      borderColor: hue.withValues(alpha: 0.25),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: p.ink(hue)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) Text(title!, style: context.text.titleSmall?.copyWith(color: p.ink(hue))),
                if (text.isNotEmpty) Text(text, style: context.text.bodyMedium?.copyWith(color: p.ink(hue))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ hero band

class _RankHero extends StatelessWidget {
  const _RankHero({required this.child, required this.data});

  final Child child;
  final RankData data;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final mine = data.mine;
    const onHero = Colors.white;
    final shape = BorderRadius.circular(Radii.hero);
    final group = data.standard == null ? child.classLine : l.rankGroup(data.standard!, data.batch ?? '–');
    final genderLine = mine?.genderRank == null || mine?.genderOutOf == null
        ? null
        : (isGirl(child.gender) ? l.rankAmongGirls : l.rankAmongBoys)(mine!.genderRank!, mine.genderOutOf!);

    return Semantics(
      container: true,
      label: mine == null
          ? '${l.classRank}: ${l.rankNotRanked}'
          : '${l.classRank}: ${l.rankTeaser(mine.rank, mine.outOf)}, $group',
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: shape,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: p.inkGradient,
            stops: const [0, 0.55, 1],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: p.isDark ? 0.45 : 0.22),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: shape,
          child: CustomPaint(
            painter: _PodiumArt(gold: p.highlighter),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _GlassPill(icon: Icons.school_rounded, text: group),
                            const SizedBox(height: 14),
                            if (mine != null) ...[
                              Highlight(
                                full: true,
                                child: Text(
                                  '#${mine.rank}',
                                  style: context.text.displayLarge?.copyWith(
                                    color: p.onHighlighter,
                                    fontSize: 56,
                                    height: 1.0,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l.rankOutOf(mine.outOf),
                                style: context.text.titleMedium?.copyWith(color: onHero.withValues(alpha: 0.9)),
                              ),
                            ] else ...[
                              Text(
                                l.rankNotRanked,
                                style: context.text.headlineSmall?.copyWith(color: onHero),
                              ),
                              if (data.notRankedReason != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  data.notRankedReason!,
                                  style: context.text.bodyMedium?.copyWith(color: onHero.withValues(alpha: 0.82)),
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      _GoldRing(
                        crown: mine?.isFirst ?? false,
                        child: ChildAvatar(child: child, size: 68),
                      ),
                    ],
                  ),
                  if (mine != null) ...[
                    const SizedBox(height: 18),
                    Container(height: 1, color: onHero.withValues(alpha: 0.14)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(child: _HeroStat(value: Fmt.number(mine.points), label: l.rankPoints)),
                        Expanded(
                          child: _HeroStat(value: mine.tests > 0 ? Fmt.percent(mine.percentage) : '–', label: l.rankMarks),
                        ),
                        Expanded(child: _HeroStat(value: '${mine.tests}', label: l.testsTaken)),
                      ],
                    ),
                    if (genderLine != null) ...[
                      const SizedBox(height: 10),
                      Text(genderLine, style: context.text.bodySmall?.copyWith(color: onHero.withValues(alpha: 0.75))),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelLarge?.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: context.text.titleLarge?.copyWith(color: Colors.white)),
        // Two lines: Tamil labels ("தேர்வு மதிப்பெண்") must not be cut.
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
        ),
      ],
    );
  }
}

/// Faint concentric arcs rising from the corner, like a podium spotlight.
class _PodiumArt extends CustomPainter {
  const _PodiumArt({required this.gold});

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width * 0.86, size.height * 0.08);
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(
        centre,
        70.0 + i * 46,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = gold.withValues(alpha: 0.16 - i * 0.03),
      );
    }
  }

  @override
  bool shouldRepaint(_PodiumArt old) => old.gold != gold;
}

/// The highlighter-gold ring around a photo, with a trophy for first rank.
class _GoldRing extends StatelessWidget {
  const _GoldRing({required this.child, this.crown = false});

  final Widget child;
  final bool crown;
  static const width = 3.0;

  @override
  Widget build(BuildContext context) {
    final gold = context.palette.highlighter;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(width),
          decoration: BoxDecoration(shape: BoxShape.circle, color: gold),
          child: child,
        ),
        if (crown)
          Positioned(
            right: -4,
            bottom: -4,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: gold,
                border: Border.all(color: context.palette.surface, width: 2),
              ),
              child: const Icon(Icons.emoji_events_rounded, size: 15, color: Color(0xFF0B0B0B)),
            ),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------------ goal card

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.rank, required this.childName});

  final MyRank rank;
  final String childName;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final first = rank.isFirst;
    final title = first
        ? l.rankTopOfClass
        : (rank.nextRank != null && rank.behindNextRank != null
            ? l.rankNextGoal(Fmt.number(rank.behindNextRank), rank.nextRank!)
            : l.rankBehindTopper(Fmt.number(rank.behindTopper)));
    final body = first ? l.rankTopOfClassBody(childName) : l.rankNextGoalBody(childName);
    final hue = first ? p.yellow : p.green;
    return AppCard(
      borderColor: first ? p.highlighter.withValues(alpha: 0.6) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(
            icon: first ? Icons.emoji_events_rounded : Icons.trending_up_rounded,
            hue: hue,
            size: 44,
            solid: first,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium),
                const SizedBox(height: 4),
                Text(body, style: context.text.bodySmall),
                if (!first && rank.behindTopper != null && rank.behindTopper! > 0) ...[
                  const SizedBox(height: 12),
                  // How much of the topper's score the child already has.
                  ProgressBar(
                    value: _shareOfTopper(rank.points, rank.behindTopper!),
                    color: p.green,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.rankBehindTopper(Fmt.number(rank.behindTopper)),
                    style: context.text.labelMedium?.copyWith(color: p.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ points

/// The child's points, line by line, so parents see what earns and costs points.
class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.rank, required this.breakdown, required this.childName});

  final MyRank rank;
  final RankBreakdown breakdown;
  final String childName;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final b = breakdown;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(icon: Icons.calculate_rounded, hue: p.purple, size: 36),
              const SizedBox(width: 10),
              Expanded(child: Text(l.rankBreakdownTitle(childName), style: context.text.titleMedium)),
            ],
          ),
          const SizedBox(height: Spacing.sm),
          _PointsRow(
            label: l.rankStudyRow,
            detail: l.rankStudyDetail(b.excellent, b.completed),
            points: b.studyPoints,
          ),
          _PointsRow(label: l.rankTestRow, detail: l.testsCount(b.tests), points: b.testMarks),
          if (b.discipline > 0)
            _PointsRow(
              label: l.rankDisciplineRow,
              detail: b.disciplineInformed == 0
                  ? l.rankDisciplineDetail(b.discipline)
                  : (b.disciplineInformed >= b.discipline
                      ? l.rankDisciplineInformedOnly(b.disciplineInformed)
                      : l.rankDisciplineInformedDetail(b.discipline - b.disciplineInformed, b.disciplineInformed)),
              points: b.disciplinePoints,
            ),
          if (b.critical > 0)
            _PointsRow(label: l.rankCriticalRow, detail: l.rankCriticalDetail(b.critical), points: b.criticalPoints),
          const SizedBox(height: Spacing.sm),
          const Divider(),
          const SizedBox(height: Spacing.sm),
          Row(
            children: [
              Expanded(child: Text(l.rankTotalPoints, style: context.text.titleSmall)),
              Highlight(
                child: Text(
                  Fmt.number(rank.points),
                  style: context.text.titleLarge?.copyWith(color: p.onHighlighter),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PointsRow extends StatelessWidget {
  const _PointsRow({required this.label, required this.detail, required this.points});

  final String label;
  final String detail;
  final double points;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final negative = points < 0;
    final color = points == 0 ? p.textSecondary : p.ink(negative ? p.red : p.green);
    final sign = points > 0 ? '+' : (negative ? '−' : '');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.bodyLarge),
                Text(detail, style: context.text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('$sign${Fmt.number(points.abs())}', style: context.text.titleMedium?.copyWith(color: color)),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ toppers

class _FirstRankCard extends StatelessWidget {
  const _FirstRankCard({required this.topper, required this.cacheTag});

  final RankTopper topper;
  final String cacheTag;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    return AppCard(
      borderColor: p.highlighter.withValues(alpha: 0.55),
      color: Color.alphaBlend(p.highlighter.withValues(alpha: p.isDark ? 0.08 : 0.06), p.surface),
      semanticLabel: '${l.rankFirst}: ${rankName(topper.name)}, ${l.rankPointsValue(Fmt.number(topper.points))}',
      child: ExcludeSemantics(
        child: Row(
          children: [
            _GoldRing(crown: true, child: TopperAvatar(topper: topper, size: 64, cacheTag: cacheTag)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.workspace_premium_rounded, size: 16, color: p.ink(p.yellow)),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          l.rankFirst.toUpperCase(),
                          style: context.text.labelMedium?.copyWith(color: p.ink(p.yellow), letterSpacing: 0.8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    rankName(topper.name),
                    style: context.text.titleLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(l.testsCount(topper.tests), style: context.text.bodySmall),
                      if (topper.isMyChild)
                        StatusChip(label: l.rankYourChild, style: StatusStyle.success, dense: true),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Fmt.number(topper.points), style: context.text.headlineSmall),
                Text(l.rankPoints, style: context.text.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GenderTopperCard extends StatelessWidget {
  const _GenderTopperCard({required this.topper, required this.label, required this.girl, required this.cacheTag});

  final RankTopper? topper;
  final String label;
  final bool girl;
  final String cacheTag;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hue = girl ? p.purple : p.blue;
    final t = topper;
    return AppCard(
      semanticLabel: t == null ? '$label: –' : '$label: ${rankName(t.name)}, ${context.l10n.rankPointsValue(Fmt.number(t.points))}',
      child: ExcludeSemantics(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: p.tint(hue), borderRadius: BorderRadius.circular(Radii.pill)),
              child: Text(label, style: context.text.labelMedium?.copyWith(color: p.ink(hue))),
            ),
            const SizedBox(height: 12),
            if (t == null)
              _GenderAvatar(girl: girl, size: 56, muted: true)
            else
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(shape: BoxShape.circle, color: hue),
                child: TopperAvatar(topper: t, size: 56, cacheTag: cacheTag),
              ),
            const SizedBox(height: 10),
            Text(
              t == null ? '–' : rankName(t.name),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
            if (t != null) ...[
              const SizedBox(height: 2),
              Text(
                context.l10n.rankPointsValue(Fmt.number(t.points)),
                style: context.text.titleLarge?.copyWith(color: p.ink(hue)),
              ),
              if (t.isMyChild) ...[
                const SizedBox(height: 6),
                StatusChip(label: context.l10n.rankYourChild, style: StatusStyle.success, dense: true),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// A topper's photo (protected, so the token goes along); a boy or girl
/// avatar when there is none.
class TopperAvatar extends ConsumerWidget {
  const TopperAvatar({super.key, required this.topper, required this.size, required this.cacheTag});

  final RankTopper topper;
  final double size;
  final String cacheTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fallback = _GenderAvatar(girl: topper.isGirl, size: size);
    final photo = topper.photo;
    final token = ref.watch(secureStoreProvider).token;
    if (photo == null || token == null) return fallback;
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: ApiClient.absolute(photo),
        cacheKey: 'topper:${topper.id}:$cacheTag',
        httpHeaders: {tokenHeader: token},
        imageRenderMethodForWeb: ImageRenderMethodForWeb.HttpGet,
        width: size,
        height: size,
        fit: BoxFit.cover,
        memCacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
        fadeInDuration: const Duration(milliseconds: 150),
      ),
    );
  }
}

class _GenderAvatar extends StatelessWidget {
  const _GenderAvatar({required this.girl, required this.size, this.muted = false});

  final bool girl;
  final double size;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hue = muted ? p.textTertiary : (girl ? p.purple : p.blue);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Color.alphaBlend(p.tint(hue), p.surface)),
      child: Icon(girl ? Icons.face_3_rounded : Icons.face_6_rounded, size: size * 0.7, color: p.ink(hue)),
    );
  }
}

/// The office records "Girls"/"Boys"; older data may say Female/Male.
bool isGirl(String? gender) => const {'girls', 'girl', 'female', 'f'}.contains(gender?.trim().toLowerCase());

// ------------------------------------------------------------------ teaser

/// "Class rank · #4 of 21 · 52 pts" card that opens the Rank screen. Home shows
/// this week's rank; the Tests tab passes its month. Shows a plain invitation
/// until the rank has loaded.
class RankTeaserCard extends ConsumerWidget {
  const RankTeaserCard({super.key, required this.student, this.month});

  final String student;

  /// Rank for this month (Tests tab); null = this week (Home).
  final String? month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.palette;
    final period = month == null ? RankPeriod.week : RankPeriod.month;
    final mine = ref.watch(rankProvider((student: student, period: period, key: month))).value?.data.mine;
    return AppCard(
      onTap: () => context.push(Routes.rankFor(period, month)),
      semanticLabel: [
        l.classRank,
        if (mine != null) ...[l.rankTeaser(mine.rank, mine.outOf), l.rankPointsValue(Fmt.number(mine.points))]
        else l.rankTeaserHint,
      ].join(', '),
      child: ExcludeSemantics(
        child: Row(
          children: [
            IconBadge(icon: Icons.emoji_events_rounded, hue: p.yellow, size: 44, solid: mine?.isFirst ?? false),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l.classRank} · ${period == RankPeriod.week ? l.rankThisWeek : Fmt.monthKey(month)}',
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  if (mine == null)
                    Text(l.rankTeaserHint, style: context.text.bodySmall)
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Highlight(
                          child: Text(
                            '#${mine.rank}',
                            style: context.text.titleLarge?.copyWith(color: p.onHighlighter),
                          ),
                        ),
                        Text(
                          '${l.rankOutOf(mine.outOf)} · ${l.rankPointsValue(Fmt.number(mine.points))}',
                          style: context.text.bodyMedium?.copyWith(color: p.textSecondary),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.textTertiary),
          ],
        ),
      ),
    );
  }
}

/// How much of the topper's total the child already has, for the goal bar.
double _shareOfTopper(double? points, double behind) {
  final mine = points ?? 0;
  final top = mine + behind;
  if (top <= 0) return 0;
  return (mine / top).clamp(0.0, 1.0);
}

/// "S.SANJAI RAJ [CS]" -> "S. Sanjai Raj": drops the office's stream tags and
/// tidies all-caps names for display.
String rankName(String? name) {
  final cleaned = (name ?? '').replaceAll(RegExp(r'\[[^\]]*\]'), ' ').replaceAll('.', '. ').trim();
  return cleaned
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .map((w) {
        if (w != w.toUpperCase() || !RegExp(r'[A-Z]').hasMatch(w)) return w;
        return w[0] + w.substring(1).toLowerCase();
      })
      .join(' ')
      .replaceAll(RegExp(r'\.\s+(?=\S\.)'), '.');
}
