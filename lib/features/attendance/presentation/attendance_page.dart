import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/colors.dart';
import '../../../core/grade/grade.dart';
import '../../../core/grade/grade_widgets.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ist.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/month_picker.dart';
import '../../../core/widgets/states.dart';
import '../../academics/application/academics_providers.dart';
import '../../academics/data/academics_models.dart';
import '../../academics/presentation/academics_screen.dart';
import '../../home/presentation/home_screen.dart' show localizedAttendanceStatus;

class AttendancePage extends ConsumerWidget {
  const AttendancePage({super.key, required this.student});

  final String student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(academicsMonthProvider);
    final arg = (student: student, month: month);
    final value = ref.watch(attendanceProvider(arg));
    return CachedBody<AttendanceData>(
      value: value,
      onRefresh: () => ref.read(attendanceProvider(arg).notifier).refresh(),
      header: MonthPicker(
        months: value.value?.data.months ?? const [],
        selected: month,
        onChanged: ref.read(academicsMonthProvider.notifier).set,
      ),
      builder: (context, d) {
        final l = context.l10n;
        if (d.workingDays == 0 && d.days.isEmpty) {
          return [EmptyState(message: l.noAttendanceThisMonth, icon: Icons.event_note_outlined)];
        }
        return [
          _Summary(data: d),
          const SizedBox(height: Spacing.md),
          _Calendar(data: d, month: month),
          if (d.trend.length > 1) ...[
            SectionHeader(l.attendanceTrend),
            _Trend(points: d.trend),
          ],
        ];
      },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.data});

  final AttendanceData data;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return GradeSummaryCard(
      area: GradeArea.attendance,
      percentage: data.percentage,
      details: [
        Text(l.daysPresentOf(data.attended, data.workingDays), style: context.text.bodyMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _Streak(label: l.currentStreak, value: data.currentStreak, highlight: true),
            _Streak(label: l.bestStreak, value: data.bestStreak),
          ],
        ),
      ],
      footer: [
        MiniStatWrap(
          children: [
            MiniStat(value: '${data.present}', label: l.statusPresent, color: BrandColors.success),
            MiniStat(value: '${data.absent}', label: l.statusAbsent, color: data.absent > 0 ? BrandColors.danger : null),
            MiniStat(value: '${data.late}', label: l.statusLate, color: data.late > 0 ? BrandColors.warning : null),
            MiniStat(value: '${data.earlyOuts}', label: l.earlyOuts),
          ],
        ),
      ],
    );
  }
}

class _Streak extends StatelessWidget {
  const _Streak({required this.label, required this.value, this.highlight = false});

  final String label;
  final int value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: ${context.l10n.daysCount(value)}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 18,
            color: highlight && value > 0 ? BrandColors.warning : context.appColors.textSecondary,
          ),
          const SizedBox(width: 2),
          Text('$value', style: context.text.titleSmall),
          const SizedBox(width: 4),
          Flexible(child: Text(label, style: context.text.bodySmall)),
        ],
      ),
    );
  }
}

class _Calendar extends StatelessWidget {
  const _Calendar({required this.data, required this.month});

  final AttendanceData data;
  final String month;

  @override
  Widget build(BuildContext context) {
    final first = Ist.parseMonth(month) ?? Ist.today();
    final last = DateTime(first.year, first.month + 1, 0);
    final byDay = {for (final d in data.days) if (d.date != null) Ist.dateKey(d.date!): d};
    final dark = Theme.of(context).brightness == Brightness.dark;
    final locale = (Intl.defaultLocale ?? 'en').startsWith('ta') ? 'ta' : 'en_US';

    Widget dayCell(DateTime day, {bool outside = false}) {
      final rec = byDay[Ist.dateKey(day)];
      final style = rec == null ? null : StatusStyle.parse(rec.style);
      final colors = style == null ? null : StyleColors.of(style, dark ? Brightness.dark : Brightness.light);
      final today = Ist.dateKey(day) == Ist.dateKey(Ist.today());
      return Semantics(
        label: '${Fmt.date(day)}${rec?.status == null ? '' : ', ${localizedAttendanceStatus(context, rec!.status!)}'}',
        button: rec != null,
        excludeSemantics: true,
        child: Container(
          margin: const EdgeInsets.all(3),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors?.background,
            borderRadius: BorderRadius.circular(10),
            border: today ? Border.all(color: context.colors.onSurface, width: 1.5) : null,
          ),
          child: Text(
            '${day.day}',
            style: context.text.bodyMedium?.copyWith(
              color: outside ? context.appColors.hairline : (colors?.foreground ?? context.colors.onSurface),
              fontWeight: rec != null ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      );
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      child: Column(
        children: [
          TableCalendar<AttendanceDay>(
            locale: locale,
            firstDay: first,
            lastDay: last,
            focusedDay: first,
            headerVisible: false,
            availableGestures: AvailableGestures.none,
            startingDayOfWeek: StartingDayOfWeek.monday,
            rowHeight: 44,
            sixWeekMonthsEnforced: false,
            // Tall enough for large text; long (Tamil) day names shrink rather than wrap.
            daysOfWeekHeight: MediaQuery.textScalerOf(context).scale(16) + 6,
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: context.text.labelSmall!.copyWith(color: context.appColors.textSecondary),
              weekendStyle: context.text.labelSmall!.copyWith(color: context.appColors.textSecondary),
            ),
            calendarBuilders: CalendarBuilders(
              dowBuilder: (context, day) => Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      DateFormat.E(locale).format(day),
                      maxLines: 1,
                      style: context.text.labelSmall!.copyWith(color: context.appColors.textSecondary),
                    ),
                  ),
                ),
              ),
              defaultBuilder: (_, day, _) => dayCell(day),
              todayBuilder: (_, day, _) => dayCell(day),
              outsideBuilder: (_, day, _) => dayCell(day, outside: true),
              disabledBuilder: (_, day, _) => dayCell(day, outside: true),
            ),
            onDaySelected: (day, _) {
              final rec = byDay[Ist.dateKey(day)];
              if (rec != null) _showDay(context, rec);
            },
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final (style, label) in [
                (StatusStyle.success, context.l10n.statusPresent),
                (StatusStyle.warning, context.l10n.statusLate),
                (StatusStyle.info, context.l10n.statusEarlyOut),
                (StatusStyle.danger, context.l10n.statusAbsent),
                (StatusStyle.muted, context.l10n.statusHoliday),
              ])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: style.color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 4),
                    Text(label, style: context.text.bodySmall),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDay(BuildContext context, AttendanceDay d) {
    final l = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Fmt.date(d.date), style: ctx.text.titleLarge),
              const SizedBox(height: Spacing.sm),
              if (d.status != null)
                StatusChip(label: localizedAttendanceStatus(ctx, d.status!), style: StatusStyle.parse(d.style)),
              const SizedBox(height: Spacing.sm),
              InfoRow(label: l.earlyOutTime, value: d.earlyOutTime == null ? null : Fmt.time(d.earlyOutTime)),
              InfoRow(label: l.reason, value: d.earlyOutReason),
              InfoRow(label: l.remarks, value: d.remarks),
            ],
          ),
        ),
      ),
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend({required this.points});

  final List<TrendPoint> points;

  @override
  Widget build(BuildContext context) {
    final summary = points
        .map((p) => '${Fmt.monthShort(Ist.parseMonth(p.month))} ${Fmt.percent(p.percentage)}')
        .join(', ');
    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 20, 16, 8),
      child: Semantics(
        label: context.l10n.trendSemantics(summary),
        excludeSemantics: true,
        child: SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              maxY: 100,
              minY: 0,
              alignment: BarChartAlignment.spaceAround,
              barTouchData: const BarTouchData(enabled: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: 25,
                getDrawingHorizontalLine: (_) => FlLine(color: context.appColors.hairline, strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 36,
                    interval: 25,
                    getTitlesWidget: (v, _) => FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('${v.round()}%', style: context.text.labelSmall, maxLines: 1),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: MediaQuery.textScalerOf(context).scale(18) + 6,
                    getTitlesWidget: (v, _) {
                      final i = v.round();
                      if (i < 0 || i >= points.length) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            Fmt.monthShort(Ist.parseMonth(points[i].month)),
                            style: context.text.labelSmall,
                            maxLines: 1,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < points.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: (points[i].percentage ?? 0).clamp(0, 100).toDouble(),
                        width: 18,
                        borderRadius: BorderRadius.circular(6),
                        color: (Grade.of(points[i].percentage)?.color ?? BrandColors.muted)
                            .withValues(alpha: i == points.length - 1 ? 1 : 0.55),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
