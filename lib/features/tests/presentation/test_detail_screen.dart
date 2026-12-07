import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
import '../../../design/animations/entrance.dart';
import '../../academics/application/academics_providers.dart';
import '../../academics/data/academics_models.dart';
import '../../home/application/children.dart';
import '../../home/presentation/home_screen.dart' show localizedTestResult;

class TestDetailScreen extends ConsumerWidget {
  const TestDetailScreen({super.key, required this.testId});

  final String testId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final child = ref.watch(selectedChildProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.testDetails)),
      body: child == null
          ? const SizedBox.shrink()
          : Builder(builder: (context) {
              final arg = (student: child.id, testId: testId);
              return CachedBody<TestItem>(
                value: ref.watch(testDetailProvider(arg)),
                onRefresh: () => ref.read(testDetailProvider(arg).notifier).refresh(),
                builder: (context, t) {
                  final style = t.style != null ? StatusStyle.parse(t.style) : testResultStyle(t.result);
                  final hasMarks = t.marksObtained != null && t.totalMarks != null;
                  return [
                    Entrance(
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(Fmt.date(t.date), style: context.text.bodySmall),
                            const SizedBox(height: 4),
                            Text(
                              t.subjects.isEmpty ? l.test : t.subjects.join(', '),
                              style: context.text.titleLarge,
                            ),
                            const SizedBox(height: Spacing.md),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  hasMarks ? '${Fmt.number(t.marksObtained)}/${Fmt.number(t.totalMarks)}' : '–',
                                  style: context.text.displaySmall,
                                ),
                                const SizedBox(width: 12),
                                if (t.percentage != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(Fmt.percent(t.percentage), style: context.text.titleMedium),
                                  ),
                              ],
                            ),
                            if (t.result != null) ...[
                              const SizedBox(height: Spacing.sm),
                              StatusChip(label: localizedTestResult(context, t.result!), style: style),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: Spacing.md),
                    Entrance(
                      index: 1,
                      child: AppCard(
                        child: Column(
                          children: [
                            InfoRow(label: l.passMarks, value: t.passMarks == null ? null : Fmt.number(t.passMarks)),
                            InfoRow(label: l.lessonsCovered, value: t.covered),
                            InfoRow(label: l.remarks, value: t.remarks),
                          ],
                        ),
                      ),
                    ),
                  ];
                },
              );
            }),
    );
  }
}
