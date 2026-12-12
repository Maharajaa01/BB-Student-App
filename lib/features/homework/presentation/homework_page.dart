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
import '../../../design/components/highlight.dart';
import '../../../design/components/surfaces.dart';
import '../../academics/application/academics_providers.dart';
import '../../academics/application/academics_tab.dart';
import '../../academics/data/academics_models.dart';
import '../../academics/presentation/academic_sections.dart';
import '../../academics/presentation/academics_screen.dart';

/// Homework the academy has set for the child: what is still to do, then
/// everything given in the chosen month.
class HomeworkPage extends ConsumerWidget {
  const HomeworkPage({super.key, required this.student});

  final String student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(academicsMonthProvider);
    final arg = (student: student, month: month);
    final value = ref.watch(homeworkProvider(arg));
    return CachedBody<HomeworkData>(
      value: value,
      onRefresh: () => ref.read(homeworkProvider(arg).notifier).refresh(),
      header: const AcademicsSectionTitle(tab: AcademicsTab.homework),
      builder: (context, d) {
        final l = context.l10n;
        final today = Ist.today();
        final byDay = <String, List<HomeworkItem>>{};
        for (final h in d.homework) {
          byDay.putIfAbsent(h.date == null ? '' : Ist.dateKey(h.date!), () => []).add(h);
        }
        return staggered([
          SectionHeader(l.homeworkToDo),
          if (d.upcoming.isEmpty)
            EmptyState(message: l.homeworkNonePending, icon: Icons.celebration_rounded)
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < d.upcoming.length; i++) ...[
                    if (i > 0) const Divider(indent: 16, endIndent: 16),
                    HomeworkTile(item: d.upcoming[i], today: today, showDue: true),
                  ],
                ],
              ),
            ),
          SectionHeader(l.homeworkGiven),
          MonthPicker(
            months: d.months,
            selected: month,
            onChanged: ref.read(academicsMonthProvider.notifier).set,
          ),
          const SizedBox(height: Spacing.sm),
          if (d.homework.isEmpty)
            EmptyState(message: l.homeworkNoneThisMonth, icon: Icons.menu_book_rounded)
          else
            for (final day in byDay.values) ...[
              Padding(
                padding: const EdgeInsets.only(top: Spacing.sm, bottom: 6, left: 4),
                child: Text(
                  Fmt.weekdayDate(day.first.date),
                  style: context.text.labelLarge?.copyWith(color: context.palette.textSecondary),
                ),
              ),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < day.length; i++) ...[
                      if (i > 0) const Divider(indent: 16, endIndent: 16),
                      HomeworkTile(item: day[i], today: today, showDue: day[i].isDue),
                    ],
                  ],
                ),
              ),
            ],
          const SizedBox(height: Spacing.md),
        ]);
      },
    );
  }
}

/// "Due today" / "Due tomorrow" / "Due 24 Oct" / "Past due date".
String homeworkDueLabel(BuildContext context, HomeworkItem h, DateTime today) {
  final l = context.l10n;
  return switch (h.daysLeft(today)) {
    null => '',
    0 => l.homeworkDueToday,
    1 => l.homeworkDueTomorrow,
    final n when n < 0 => l.homeworkPastDue,
    _ => l.homeworkDueOn(Fmt.shortDate(h.dueDate ?? h.date)),
  };
}

/// One homework: subject, title, details and when it is due.
class HomeworkTile extends StatelessWidget {
  const HomeworkTile({
    super.key,
    required this.item,
    required this.today,
    this.showDue = true,
    this.maxLines,
    this.padding = const EdgeInsets.fromLTRB(14, 12, 14, 12),
  });

  final HomeworkItem item;
  final DateTime today;
  final bool showDue;

  /// Clamp the details (Home shows a short version).
  final int? maxLines;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final due = homeworkDueLabel(context, item, today);
    final dueToday = item.daysLeft(today) == 0;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon: Icons.menu_book_rounded, hue: p.red, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.subject != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      item.subject!,
                      style: t.labelMedium?.copyWith(color: p.ink(p.red), fontWeight: FontWeight.w700),
                    ),
                  ),
                Text(item.title, style: t.bodyLarge?.copyWith(color: p.textPrimary, fontWeight: FontWeight.w600)),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    maxLines: maxLines,
                    overflow: maxLines == null ? null : TextOverflow.ellipsis,
                    style: t.bodyMedium?.copyWith(color: p.textSecondary),
                  ),
                ],
                if (showDue && due.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  if (dueToday)
                    Highlight(
                      child: Text(due, style: t.labelMedium?.copyWith(color: p.textPrimary, fontWeight: FontWeight.w700)),
                    )
                  else
                    Text(due, style: t.labelMedium?.copyWith(color: p.textTertiary, fontWeight: FontWeight.w600)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
