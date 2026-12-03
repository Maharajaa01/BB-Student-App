import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/month_picker.dart';
import '../../../core/widgets/states.dart';
import '../../academics/application/academics_providers.dart';
import '../../academics/data/academics_models.dart';
import '../../academics/presentation/academics_screen.dart';

class BehaviourPage extends ConsumerWidget {
  const BehaviourPage({super.key, required this.student});

  final String student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(academicsMonthProvider);
    final arg = (student: student, month: month);
    final value = ref.watch(behaviourProvider(arg));
    return CachedBody<BehaviourData>(
      value: value,
      onRefresh: () => ref.read(behaviourProvider(arg).notifier).refresh(),
      header: MonthPicker(
        months: value.value?.data.months ?? const [],
        selected: month,
        onChanged: ref.read(academicsMonthProvider.notifier).set,
      ),
      builder: (context, d) {
        final l = context.l10n;
        if (d.gradedDays == 0 && d.incidents.isEmpty) {
          return [EmptyState(message: l.noBehaviourGraded, icon: Icons.emoji_emotions_outlined)];
        }
        final rating = d.rating;
        return [
          // Lead with the positive.
          AppCard(
            color: rating?.key == 'attention' ? null : BrandColors.mint,
            borderColor: rating?.key == 'attention' ? null : BrandColors.mint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.goodDays,
                  style: context.text.labelLarge?.copyWith(
                    color: rating?.key == 'attention' ? null : BrandColors.onMint,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  Fmt.percent(d.goodPercentage),
                  style: context.text.displaySmall?.copyWith(
                    fontSize: 44,
                    color: rating?.key == 'attention' ? null : BrandColors.onMint,
                  ),
                ),
                if (rating?.label != null) ...[
                  const SizedBox(height: 6),
                  StatusChip(label: rating!.label!, style: ratingStyle(rating.key)),
                ],
                const SizedBox(height: Spacing.md),
                MiniStatWrap(
                  children: [
                    MiniStat(value: '${d.goodDays}', label: l.good, color: BrandColors.success),
                    MiniStat(value: '${d.disciplineDays}', label: l.disciplineRemark, color: BrandColors.warning),
                    MiniStat(value: '${d.criticalDays}', label: l.critical, color: BrandColors.danger),
                  ],
                ),
              ],
            ),
          ),
          if (d.topReasons.isNotEmpty) ...[
            SectionHeader(l.mostCommonRemarks),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in d.topReasons)
                  StatusChip(label: '${r.reason ?? ''} · ${r.count}', style: StatusStyle.warning),
              ],
            ),
          ],
          SectionHeader(l.remarks),
          if (d.incidents.isEmpty)
            EmptyState(message: l.noBehaviourRemarks, icon: Icons.celebration_rounded)
          else
            for (final i in d.incidents) ...[
              _IncidentCard(incident: i),
              const SizedBox(height: Spacing.sm),
            ],
        ];
      },
    );
  }
}

class _IncidentCard extends StatelessWidget {
  const _IncidentCard({required this.incident});

  final Incident incident;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(Fmt.weekdayDate(incident.date), style: context.text.titleSmall)),
              if (incident.result != null)
                StatusChip(label: incident.result!, style: StatusStyle.parse(incident.style), dense: true),
            ],
          ),
          if (incident.reasons.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final r in incident.reasons) StatusChip(label: r, style: StatusStyle.muted, dense: true),
              ],
            ),
          ],
          if (incident.remarks != null) ...[
            const SizedBox(height: 8),
            Text(incident.remarks!, style: context.text.bodyMedium),
          ],
        ],
      ),
    );
  }
}
