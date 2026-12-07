import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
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
import '../../home/presentation/home_screen.dart' show localizedTestResult;
import '../../performance/presentation/performance_page.dart' show gradeColor;
import '../../rank/presentation/rank_screen.dart' show RankTeaserCard;

class TestsPage extends ConsumerWidget {
  const TestsPage({super.key, required this.student});

  final String student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(academicsMonthProvider);
    final arg = (student: student, month: month);
    final value = ref.watch(testsProvider(arg));
    return CachedBody<TestsData>(
      value: value,
      onRefresh: () => ref.read(testsProvider(arg).notifier).refresh(),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AcademicsSectionTitle(tab: AcademicsTab.tests),
          MonthPicker(
            months: value.value?.data.months ?? const [],
            selected: month,
            onChanged: ref.read(academicsMonthProvider.notifier).set,
          ),
        ],
      ),
      builder: (context, d) {
        final l = context.l10n;
        final p = context.palette;
        if (d.tests.isEmpty) return [EmptyState(message: l.noTestsThisMonth, icon: Icons.assignment_rounded)];
        return staggered([
          RankTeaserCard(student: student, month: month),
          const SizedBox(height: Spacing.md),
          GradeSummaryCard(
            area: GradeArea.tests,
            showTitle: false,
            percentage: d.averagePercentage,
            caption: l.averageMarks,
            footer: [
              MiniStatWrap(
                children: [
                  MiniStat(value: '${d.testsTaken}', label: l.testsTaken),
                  MiniStat(value: Fmt.percent(d.passRate), label: l.passRate),
                  MiniStat(value: '${d.fullMarks}', label: l.fullMarks, color: p.green),
                  MiniStat(value: '${d.failed}', label: l.resultFail, color: d.failed > 0 ? p.red : null),
                ],
              ),
            ],
          ),
          if (d.bySubject.isNotEmpty) ...[
            SectionHeader(l.bySubject),
            AppCard(
              child: Column(
                children: [
                  for (var i = 0; i < d.bySubject.length; i++) ...[
                    if (i > 0) const SizedBox(height: 14),
                    _SubjectBar(stat: d.bySubject[i]),
                  ],
                ],
              ),
            ),
          ],
          SectionHeader(l.tests),
          for (final t in d.tests) ...[
            TestTile(test: t, onTap: t.testId == null ? null : () => context.push(Routes.test(t.testId!))),
            const SizedBox(height: Spacing.sm),
          ],
        ]);
      },
    );
  }
}

class _SubjectBar extends StatelessWidget {
  const _SubjectBar({required this.stat});

  final SubjectStat stat;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Semantics(
      label:
          '${stat.subject}: ${Fmt.percent(stat.averagePercentage)}, ${l.testsCount(stat.tests)}, ${l.failedCount(stat.failed)}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(stat.subject ?? '', style: context.text.labelLarge)),
              if (stat.failed > 0) ...[
                Text(
                  l.failedCount(stat.failed),
                  style: context.text.labelMedium?.copyWith(color: context.palette.ink(context.palette.red)),
                ),
                const SizedBox(width: 8),
              ],
              Text(Fmt.percent(stat.averagePercentage), style: context.text.titleSmall),
            ],
          ),
          const SizedBox(height: 6),
          ProgressBar(value: (stat.averagePercentage ?? 0) / 100, color: gradeColor(context, stat.averagePercentage)),
        ],
      ),
    );
  }
}

class TestTile extends StatelessWidget {
  const TestTile({super.key, required this.test, this.onTap});

  final TestItem test;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final muted = test.notTaken;
    final style = test.style != null ? StatusStyle.parse(test.style) : testResultStyle(test.result);
    final hasMarks = test.marksObtained != null && test.totalMarks != null;
    final fg = muted ? context.palette.textSecondary : null;
    return Opacity(
      opacity: muted ? 0.7 : 1,
      child: AppCard(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(Fmt.date(test.date), style: context.text.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    test.subjects.isEmpty ? l.test : test.subjects.join(', '),
                    style: context.text.titleMedium?.copyWith(color: fg),
                  ),
                  if (test.covered != null) ...[
                    const SizedBox(height: 4),
                    Text(test.covered!, style: context.text.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                  if (test.result != null) ...[
                    const SizedBox(height: 8),
                    StatusChip(label: localizedTestResult(context, test.result!), style: style, dense: true),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (hasMarks)
                  Text(
                    '${Fmt.number(test.marksObtained)}/${Fmt.number(test.totalMarks)}',
                    style: context.text.headlineSmall?.copyWith(color: fg),
                  )
                else
                  Text('–', style: context.text.headlineSmall?.copyWith(color: fg)),
                if (test.percentage != null) Text(Fmt.percent(test.percentage), style: context.text.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
