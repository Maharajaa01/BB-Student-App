import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/grade/grade.dart';
import '../../../core/grade/grade_widgets.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/month_picker.dart';
import '../../../core/widgets/states.dart';
import '../../academics/application/academics_providers.dart';
import '../../academics/data/academics_models.dart';
import '../../academics/presentation/academics_screen.dart';
import '../../academics/application/academics_tab.dart';
import '../../academics/presentation/academic_sections.dart';
import '../../../design/animations/entrance.dart';

/// A percentage's colour on the management's five-step scale; the theme's
/// muted ink when there is no score.
Color gradeColor(BuildContext context, double? score) => Grade.of(score)?.color ?? StatusStyle.muted.resolve(context);

class PerformancePage extends ConsumerWidget {
  const PerformancePage({super.key, required this.student});

  final String student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(academicsMonthProvider);
    final arg = (student: student, month: month);
    final value = ref.watch(performanceProvider(arg));
    return CachedBody<PerformanceData>(
      value: value,
      onRefresh: () => ref.read(performanceProvider(arg).notifier).refresh(),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AcademicsSectionTitle(tab: AcademicsTab.performance),
          MonthPicker(
            months: value.value?.data.months ?? const [],
            selected: month,
            onChanged: ref.read(academicsMonthProvider.notifier).set,
          ),
        ],
      ),
      builder: (context, d) {
        final l = context.l10n;
        final cards = d.cards.where((c) => c.entries > 0).toList();
        if (cards.isEmpty && d.days.isEmpty) {
          return [EmptyState(message: l.noPerformanceThisMonth, icon: Icons.menu_book_rounded)];
        }
        return staggered([
          GradeSummaryCard(area: GradeArea.study, percentage: d.overallScore, caption: l.overallScoreHint),
          for (final c in cards) ...[const SizedBox(height: Spacing.md), _CategoryCard(card: c)],
          if (d.days.isNotEmpty) ...[SectionHeader(l.dayByDay), for (final day in d.days) _DayGroup(day: day)],
        ]);
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.card});

  final PerformanceCard card;

  @override
  Widget build(BuildContext context) {
    final color = gradeColor(context, card.score);
    return AppCard(
      semanticLabel: '${card.label ?? card.category}: ${Fmt.percent(card.score)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(card.label ?? card.category ?? '', style: context.text.titleMedium)),
              Text(Fmt.percent(card.score), style: context.text.titleLarge?.copyWith(color: color)),
            ],
          ),
          const SizedBox(height: 10),
          ProgressBar(value: (card.score ?? 0) / 100, color: color),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final r in card.results)
                StatusChip(label: '${r.result ?? ''} · ${r.count}', style: StatusStyle.parse(r.style), dense: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayGroup extends StatelessWidget {
  const _DayGroup({required this.day});

  final PerformanceDay day;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Text(Fmt.weekdayDate(day.date), style: context.text.titleSmall),
            ),
            for (var i = 0; i < day.entries.length; i++) ...[
              if (i > 0) const Divider(indent: 16, endIndent: 16),
              _EntryRow(entry: day.entries[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry});

  final PerformanceEntry entry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(entry.label ?? entry.category ?? '', style: context.text.labelLarge)),
              if (entry.result != null)
                StatusChip(label: entry.result!, style: StatusStyle.parse(entry.style), dense: true),
            ],
          ),
          if (entry.covered != null) ...[
            const SizedBox(height: 4),
            Text(entry.covered!, style: context.text.bodyMedium),
          ],
          if (entry.remarks != null) ...[
            const SizedBox(height: 4),
            Text(entry.remarks!, style: context.text.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          ],
        ],
      ),
    );
  }
}
