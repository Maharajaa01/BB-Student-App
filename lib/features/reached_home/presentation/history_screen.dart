import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ist.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/month_picker.dart';
import '../../../core/widgets/states.dart';
import '../../../design/animations/entrance.dart';
import '../../home/application/children.dart';
import '../application/reached_home_providers.dart';
import '../data/reached_home_models.dart';
import 'reached_home_card.dart';

/// Reached Home report: for the chosen month, what time the child got home
/// each day, how long after class that was, and which days were late.
class ReachedHomeHistoryScreen extends ConsumerStatefulWidget {
  const ReachedHomeHistoryScreen({super.key});

  @override
  ConsumerState<ReachedHomeHistoryScreen> createState() => _ReachedHomeHistoryScreenState();
}

class _ReachedHomeHistoryScreenState extends ConsumerState<ReachedHomeHistoryScreen> {
  String _month = Ist.currentMonthKey();
  bool _lateOnly = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final child = ref.watch(selectedChildProvider);
    return Scaffold(
      appBar: AppBar(title: Text(child == null ? l.reachedHomeHistory : l.historyFor(child.firstName))),
      body: child == null
          ? const SizedBox.shrink()
          : Builder(
              builder: (context) {
                final arg = (student: child.id, month: _month);
                final value = ref.watch(reachedHomeHistoryProvider(arg));
                return CachedBody<ReachedHomeHistory>(
                  value: value,
                  onRefresh: () => ref.read(reachedHomeHistoryProvider(arg).notifier).refresh(),
                  header: MonthPicker(
                    months: MonthPicker.fallbackMonths(),
                    selected: _month,
                    onChanged: (m) => setState(() {
                      _month = m;
                      _lateOnly = false;
                    }),
                  ),
                  builder: (context, h) {
                    final late = h.lateDays;
                    final shown = _lateOnly ? late : h.days;
                    return [
                      Entrance(
                        child: _Summary(history: h, lateCount: late.length),
                      ),
                      const SizedBox(height: Spacing.md),
                      if (h.days.isEmpty)
                        Entrance(
                          index: 1,
                          child: EmptyState(message: l.noConfirmationsThisMonth, icon: Icons.home_outlined),
                        )
                      else ...[
                        if (h.days.any((d) => d.minutesAfterEnd != null)) ...[
                          Entrance(index: 1, child: _TimeToHomeChart(history: h)),
                          const SizedBox(height: Spacing.md),
                        ],
                        Entrance(
                          index: 2,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: SegmentedButton<bool>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment(value: false, label: Text(l.filterAllDays(h.days.length))),
                                ButtonSegment(value: true, label: Text(l.filterLateDays(late.length))),
                              ],
                              selected: {_lateOnly},
                              onSelectionChanged: (s) => setState(() => _lateOnly = s.first),
                            ),
                          ),
                        ),
                        const SizedBox(height: Spacing.sm),
                        if (shown.isEmpty)
                          Entrance(
                            index: 3,
                            child: EmptyState(message: l.noLateDaysThisMonth, icon: Icons.verified_rounded),
                          )
                        else
                          Entrance(
                            index: 3,
                            child: AppCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  for (var i = 0; i < shown.length; i++) ...[
                                    if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                                    _DayRow(day: shown[i], late: shown[i].isLate(h.lateAfterMinutes)),
                                  ],
                                ],
                              ),
                            ),
                          ),
                      ],
                    ];
                  },
                );
              },
            ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.history, required this.lateCount});

  final ReachedHomeHistory history;
  final int lateCount;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final h = history;
    String mins(int? m) => m == null ? '–' : l.minutesShort(m);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MiniStatWrap(
            children: [
              MiniStat(value: '${h.confirmedDays}', label: l.daysConfirmed),
              MiniStat(value: mins(h.averageMinutes), label: l.averageTimeToHome, highlight: h.averageMinutes != null),
              MiniStat(value: mins(h.longestMinutes), label: l.longestTimeToHome),
              MiniStat(value: '$lateCount', label: l.lateDaysLabel, color: lateCount > 0 ? context.palette.red : null),
            ],
          ),
          const SizedBox(height: Spacing.sm),
          Text(l.lateRule(h.lateAfterMinutes), style: context.text.bodySmall),
        ],
      ),
    );
  }
}

/// One bar per confirmed day (oldest left): minutes from class end to home.
/// The dashed red line is the late mark; bars past it are red.
class _TimeToHomeChart extends StatelessWidget {
  const _TimeToHomeChart({required this.history});

  final ReachedHomeHistory history;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final days = [
      for (final d in history.chronological)
        if (d.minutesAfterEnd != null) d,
    ];
    final limit = history.lateAfterMinutes.toDouble();
    final top = math.max(limit, days.map((d) => d.minutesAfterEnd!).reduce(math.max).toDouble());
    final maxY = (top * 1.15 / 15).ceil() * 15.0;
    final interval = maxY <= 90 ? 15.0 : (maxY <= 180 ? 30.0 : 60.0);
    final labelEvery = days.length <= 10 ? 1 : (days.length <= 20 ? 2 : 3);
    final lateCount = days.where((d) => d.isLate(history.lateAfterMinutes)).length;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8, bottom: 12),
            child: Wrap(
              spacing: Spacing.md,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l.timeToHomeChartTitle, style: context.text.titleSmall),
                _Legend(color: p.safety, label: l.onTimeLabel),
                _Legend(color: p.red, label: l.statusLate),
              ],
            ),
          ),
          Semantics(
            label: l.timeToHomeChartSemantics(lateCount, days.length),
            excludeSemantics: true,
            child: SizedBox(
              height: 190,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: maxY,
                  alignment: BarChartAlignment.spaceAround,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => p.inkBand,
                      getTooltipItem: (group, _, _, _) {
                        final d = days[group.x];
                        return BarTooltipItem(
                          '${Fmt.weekdayDate(d.date)}\n${Fmt.timeOfInstant(d.confirmedAt)} · '
                          '${l.minutesShort(d.minutesAfterEnd!)}',
                          context.text.labelMedium!.copyWith(color: p.onInkBand),
                        );
                      },
                    ),
                  ),
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    horizontalInterval: interval,
                    getDrawingHorizontalLine: (_) => FlLine(color: p.hairline, strokeWidth: 1),
                  ),
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(y: limit, color: p.red, strokeWidth: 1.5, dashArray: const [6, 4]),
                    ],
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        interval: interval,
                        getTitlesWidget: (v, _) => FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('${v.round()}', style: context.text.labelSmall, maxLines: 1),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: MediaQuery.textScalerOf(context).scale(18) + 6,
                        getTitlesWidget: (v, _) {
                          final i = v.round();
                          if (i < 0 || i >= days.length || i % labelEvery != 0) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('${days[i].date?.day ?? ''}', style: context.text.labelSmall, maxLines: 1),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < days.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: math.max(days[i].minutesAfterEnd!.toDouble(), 1),
                            width: days.length > 20 ? 6 : (days.length > 10 ? 10 : 16),
                            borderRadius: BorderRadius.circular(4),
                            color: days[i].isLate(history.lateAfterMinutes) ? p.red : p.safety,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 6),
        Text(label, style: context.text.labelSmall),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day, required this.late});

  final ReachedHomeDay day;
  final bool late;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final details = [
      if (day.tuitionEndTime != null) l.classEndedAt(Fmt.time(day.tuitionEndTime)),
      if (day.minutesAfterEnd != null) l.minutesAfterClass(day.minutesAfterEnd!),
      if (day.confirmedByRelation != null) l.byRelation(day.confirmedByRelation!),
    ].join(' · ');
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The teacher's red-pen margin mark on a late day.
          Container(width: 3, color: late ? p.red : Colors.transparent),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(13, Spacing.md, Spacing.md, Spacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 92, child: Text(Fmt.weekdayDate(day.date), style: context.text.titleSmall)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              day.confirmedAt == null ? '–' : l.reachedHomeAt(Fmt.timeOfInstant(day.confirmedAt)),
                              style: context.text.bodyLarge?.copyWith(color: late ? p.red : null),
                            ),
                            if (late) StatusChip(label: l.statusLate, style: StatusStyle.danger, dense: true),
                          ],
                        ),
                        if (details.isNotEmpty) Text(details, style: context.text.bodySmall),
                        if (day.locationCheck != null) ...[
                          const SizedBox(height: 6),
                          LocationBadge(check: day.locationCheck!),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
