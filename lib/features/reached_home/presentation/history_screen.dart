import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ist.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/month_picker.dart';
import '../../../core/widgets/states.dart';
import '../../../design/animations/entrance.dart';
import '../../home/application/children.dart';
import '../application/reached_home_providers.dart';
import '../data/reached_home_models.dart';
import 'reached_home_card.dart';

class ReachedHomeHistoryScreen extends ConsumerStatefulWidget {
  const ReachedHomeHistoryScreen({super.key});

  @override
  ConsumerState<ReachedHomeHistoryScreen> createState() => _ReachedHomeHistoryScreenState();
}

class _ReachedHomeHistoryScreenState extends ConsumerState<ReachedHomeHistoryScreen> {
  String _month = Ist.currentMonthKey();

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
                    onChanged: (m) => setState(() => _month = m),
                  ),
                  builder: (context, h) => [
                    Entrance(
                      child: AppCard(
                        child: MiniStatWrap(
                          children: [
                            MiniStat(value: '${h.confirmedDays}', label: l.daysConfirmed),
                            MiniStat(
                              value: h.averageMinutes == null ? '–' : l.minutesShort(h.averageMinutes!),
                              label: l.averageTimeToHome,
                              highlight: h.averageMinutes != null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: Spacing.md),
                    if (h.days.isEmpty)
                      Entrance(index: 1, child: EmptyState(message: l.noConfirmationsThisMonth, icon: Icons.home_outlined))
                    else
                      Entrance(
                        index: 1,
                        child: AppCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (var i = 0; i < h.days.length; i++) ...[
                                if (i > 0) const Divider(indent: 16, endIndent: 16),
                                _DayRow(day: h.days[i]),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day});

  final ReachedHomeDay day;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final details = [
      if (day.tuitionEndTime != null) l.classEndedAt(Fmt.time(day.tuitionEndTime)),
      if (day.minutesAfterEnd != null) l.minutesAfterClass(day.minutesAfterEnd!),
      if (day.confirmedByRelation != null) l.byRelation(day.confirmedByRelation!),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.all(Spacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 92, child: Text(Fmt.weekdayDate(day.date), style: context.text.titleSmall)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day.confirmedAt == null ? '–' : l.reachedHomeAt(Fmt.timeOfInstant(day.confirmedAt)),
                  style: context.text.bodyLarge,
                ),
                if (details.isNotEmpty) Text(details, style: context.text.bodySmall),
                if (day.locationCheck != null) ...[const SizedBox(height: 6), LocationBadge(check: day.locationCheck!)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
