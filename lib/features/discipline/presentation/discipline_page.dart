import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ist.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
import '../../academics/application/academics_providers.dart';
import '../../academics/data/academics_models.dart';
import '../../../design/components/surfaces.dart';
import '../../academics/application/academics_tab.dart';
import '../../academics/presentation/academic_sections.dart';
import '../../../design/animations/entrance.dart';

class DisciplinePage extends ConsumerWidget {
  const DisciplinePage({super.key, required this.student});

  final String student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(disciplineProvider(student));
    return CachedBody<DisciplineData>(
      value: value,
      onRefresh: () => ref.read(disciplineProvider(student).notifier).refresh(),
      header: const AcademicsSectionTitle(tab: AcademicsTab.discipline),
      builder: (context, d) {
        final l = context.l10n;
        final p = context.palette;
        final past = d.pastMonths;
        return staggered([
          const SizedBox(height: Spacing.sm),
          _MonthCard(month: d.thisMonth, data: d, title: l.thisMonth, big: true),
          if (past.isNotEmpty) ...[
            SectionHeader(l.pastMonths),
            for (final m in past) ...[
              _MonthCard(month: m, data: d, title: m.label ?? Fmt.monthKey(m.month)),
              const SizedBox(height: Spacing.sm),
            ],
          ],
          if (d.latePermissions.isNotEmpty) ...[
            SectionHeader(l.latePermissions),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < d.latePermissions.length; i++) ...[
                    if (i > 0) const Divider(indent: 16, endIndent: 16),
                    ListTile(
                      leading: IconBadge(icon: Icons.schedule_rounded, hue: p.orange, size: 36),
                      title: Text(
                        [
                          Fmt.date(d.latePermissions[i].date),
                          Fmt.time(d.latePermissions[i].time),
                        ].where((s) => s.isNotEmpty).join(' · '),
                      ),
                      subtitle: d.latePermissions[i].reason == null ? null : Text(d.latePermissions[i].reason!),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (d.disciplinePermissions.isNotEmpty) ...[
            SectionHeader(l.disciplinePermissions),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < d.disciplinePermissions.length; i++) ...[
                    if (i > 0) const Divider(indent: 16, endIndent: 16),
                    ListTile(
                      leading: IconBadge(icon: Icons.event_available_rounded, hue: p.blue, size: 36),
                      title: Text(_range(d.disciplinePermissions[i])),
                      subtitle: d.disciplinePermissions[i].remarks == null
                          ? null
                          : Text(d.disciplinePermissions[i].remarks!),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: Spacing.md),
          Text(l.disciplineFooter, style: context.text.bodySmall, textAlign: TextAlign.center),
        ]);
      },
    );
  }

  static String _range(DisciplinePermission p) {
    if (p.fromDate == null) return Fmt.date(p.toDate);
    if (p.toDate == null || Ist.dateKey(p.toDate!) == Ist.dateKey(p.fromDate!)) return Fmt.date(p.fromDate);
    return '${Fmt.shortDate(p.fromDate)} – ${Fmt.date(p.toDate)}';
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({required this.month, required this.data, required this.title, this.big = false});

  final MistakeMonth month;
  final DisciplineData data;
  final String title;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final style = StatusStyle.parse(month.style);
    final colors = StyleColors.fromContext(context, style);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: Text(title, style: big ? context.text.titleMedium : context.text.titleSmall)),
              Text(
                '${month.mistakes}',
                style: (big ? context.text.displaySmall : context.text.titleLarge)?.copyWith(color: colors.accent),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(l.mistakesLabel(month.mistakes), style: context.text.bodySmall),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ThresholdTrack(
            value: month.mistakes,
            call: data.call,
            meeting: data.meeting,
            review: data.review,
            color: colors.accent,
            showLabels: big,
          ),
          if (month.message != null) ...[
            const SizedBox(height: 12),
            Text(month.message!, style: context.text.bodyMedium),
          ] else if (big && month.mistakes == 0) ...[
            const SizedBox(height: 12),
            Text(l.noMistakesMessage, style: context.text.bodyMedium),
          ],
          if (month.hasBreakdown && month.mistakes > 0) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                StatusChip(label: '${l.tests} · ${month.test ?? 0}', style: StatusStyle.muted, dense: true),
                StatusChip(label: '${l.study} · ${month.study ?? 0}', style: StatusStyle.muted, dense: true),
                StatusChip(label: '${l.behaviour} · ${month.behaviour ?? 0}', style: StatusStyle.muted, dense: true),
              ],
            ),
          ],
          if (month.followUp.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final f in month.followUp)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      f.done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                      size: 20,
                      color: f.done ? context.palette.green : context.palette.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        f.done
                            ? (f.on == null ? l.stepDone(f.step ?? '') : l.stepDoneOn(f.step ?? '', Fmt.date(f.on)))
                            : l.stepPending(f.step ?? ''),
                        style: context.text.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Mistakes on a track with marks at the call / meeting / review thresholds.
class ThresholdTrack extends StatelessWidget {
  const ThresholdTrack({
    super.key,
    required this.value,
    required this.call,
    required this.meeting,
    required this.review,
    required this.color,
    this.showLabels = true,
  });

  final int value;
  final int call;
  final int meeting;
  final int review;
  final Color color;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final max = (review * 1.2).ceil().clamp(1, 1000);
    return Semantics(
      label: l.thresholdSemantics(value, call, meeting, review),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, c) {
          double x(int v) => (v / max).clamp(0, 1) * c.maxWidth;
          final marks = [(call, l.thresholdCall), (meeting, l.thresholdMeeting), (review, l.thresholdReview)];
          final track = SizedBox(
            height: showLabels ? 30 : 12,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 2,
                  child: ProgressBar(value: value / max, color: color),
                ),
                for (final (v, _) in marks) ...[
                  Positioned(
                    left: x(v) - 1,
                    top: 0,
                    child: Container(width: 2, height: 12, color: context.palette.textPrimary.withValues(alpha: 0.5)),
                  ),
                  // Just the number under each mark: short enough never to collide.
                  if (showLabels)
                    Positioned(
                      left: (x(v) - 12).clamp(0, c.maxWidth - 24),
                      top: 14,
                      width: 24,
                      child: Text(
                        '$v',
                        textAlign: TextAlign.center,
                        style: context.text.labelSmall?.copyWith(color: context.palette.textSecondary),
                        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.1),
                      ),
                    ),
                ],
              ],
            ),
          );
          if (!showLabels) return track;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              track,
              Wrap(
                spacing: Spacing.md,
                runSpacing: 2,
                children: [
                  for (final (v, label) in marks)
                    Text(
                      l.thresholdAt(label, v),
                      style: context.text.labelSmall?.copyWith(color: context.palette.textSecondary),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
