import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
import '../../../design/components/highlight.dart';
import '../../home/application/children.dart';
import '../application/fees_providers.dart';
import '../data/fees_models.dart';
import 'receipt_tile.dart';

class FeesScreen extends ConsumerWidget {
  const FeesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final child = ref.watch(selectedChildProvider);
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Spacing.sm),
        Semantics(header: true, child: Text(l.tabFees, style: context.text.headlineMedium)),
        const SizedBox(height: Spacing.md),
        const ChildSwitcher(),
      ],
    );
    if (child == null) {
      return SafeArea(
        bottom: false,
        child: ListView(padding: const EdgeInsets.all(Spacing.screen), children: [header]),
      );
    }
    return SafeArea(
      bottom: false,
      child: CachedBody<FeesData>(
        value: ref.watch(feesProvider(child.id)),
        onRefresh: () => ref.read(feesProvider(child.id).notifier).refresh(),
        header: header,
        loading: const ShimmerLoader(blocks: [200, 64, 64, 64]),
        builder: (context, d) => _content(context, d),
      ),
    );
  }

  List<Widget> _content(BuildContext context, FeesData d) {
    final l = context.l10n;
    final groups = {
      for (final g in FeeGroup.values)
        g: [
          for (final m in d.months)
            if (m.group == g) m,
        ],
    };
    return [
      _SummaryCard(data: d),
      if (d.yearlyPlan != null) ...[const SizedBox(height: Spacing.md), _YearlyPlanCard(plan: d.yearlyPlan!)],
      for (final (group, title) in [
        (FeeGroup.due, l.feesGroupDue),
        (FeeGroup.paid, l.feesGroupPaid),
        (FeeGroup.upcoming, l.feesGroupUpcoming),
      ])
        if (groups[group]!.isNotEmpty) ...[
          SectionHeader(title),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < groups[group]!.length; i++) ...[
                  if (i > 0) const Divider(indent: 16, endIndent: 16),
                  _MonthRow(month: groups[group]![i]),
                ],
              ],
            ),
          ),
        ],
      if (d.months.isEmpty) ...[
        const SizedBox(height: Spacing.md),
        EmptyState(message: l.noFeeMonths, icon: Icons.receipt_long_outlined),
      ],
      SectionHeader(
        l.receipts,
        trailing: d.recentReceipts.isEmpty
            ? null
            : TextButton(onPressed: () => context.push(Routes.receipts), child: Text(l.seeAll)),
      ),
      if (d.recentReceipts.isEmpty)
        EmptyState(message: l.noReceipts, icon: Icons.receipt_long_outlined)
      else
        for (final r in d.recentReceipts) ...[ReceiptTile(receipt: r), const SizedBox(height: Spacing.sm)],
    ];
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.data});

  final FeesData data;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final due = data.dueNow > 0;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.dueNow, style: context.text.labelLarge)),
              if (data.scholarship) StatusChip(label: l.scholarship, style: StatusStyle.info, dense: true),
            ],
          ),
          const SizedBox(height: 4),
          if (due)
            // The figure a parent opens Fees for, under the highlighter. The
            // overdue chip below carries the urgency, so the amount stays ink.
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Highlight(
                child: Text(
                  Fmt.money(data.dueNow),
                  style: context.text.displaySmall?.copyWith(color: context.palette.onHighlighter),
                ),
              ),
            )
          else
            Row(
              children: [
                Flexible(
                  child: Text(l.allPaid, style: context.text.displaySmall?.copyWith(color: BrandColors.success)),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.check_circle_rounded, color: BrandColors.success, size: 28),
              ],
            ),
          if (data.overdueMonths > 0) ...[
            const SizedBox(height: 8),
            StatusChip(label: l.monthsOverdue(data.overdueMonths), style: StatusStyle.danger),
          ],
          if (due) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.storefront_outlined, size: 18, color: context.appColors.textSecondary),
                const SizedBox(width: 6),
                Expanded(child: Text(l.payAtOffice, style: context.text.bodySmall)),
              ],
            ),
          ],
          const SizedBox(height: Spacing.md),
          const Divider(),
          if (data.nextDue != null)
            InfoRow(
              label: l.nextDue,
              value: [
                data.nextDue!.label,
                Fmt.money(data.nextDue!.amount),
                if (data.nextDue!.dueDate != null) l.onDate(Fmt.date(data.nextDue!.dueDate)),
              ].whereType<String>().join(' · '),
            ),
          InfoRow(label: l.totalPaid, value: data.totalPaid == null ? null : Fmt.money(data.totalPaid)),
          InfoRow(label: l.monthlyFee, value: data.monthlyFee == null ? null : Fmt.money(data.monthlyFee)),
          InfoRow(label: l.dueDay, value: data.dueDay == null ? null : l.dueOnDay(Fmt.ordinal(data.dueDay!))),
          InfoRow(label: l.academicYear, value: data.academicYear),
        ],
      ),
    );
  }
}

class _YearlyPlanCard extends StatelessWidget {
  const _YearlyPlanCard({required this.plan});

  final YearlyPlan plan;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.yearlyPlan, style: context.text.titleMedium),
          InfoRow(label: l.planAmount, value: Fmt.money(plan.amount)),
          InfoRow(label: l.pending, value: Fmt.money(plan.pending)),
          for (final p in plan.payments) InfoRow(label: Fmt.date(p.date), value: Fmt.money(p.amount)),
        ],
      ),
    );
  }
}

String localizedFeeStatus(BuildContext context, String? status) {
  final l = context.l10n;
  return switch (status) {
    'Paid' => l.feePaid,
    'Covered by starting payment' => l.feeCoveredByStart,
    'Refunded' => l.feeRefunded,
    'No fee' => l.feeNoFee,
    'Upcoming' => l.feeUpcoming,
    'Partially paid' => l.feePartial,
    'Overdue' => l.feeOverdue,
    'Due today' => l.feeDueToday,
    _ => status ?? '',
  };
}

class _MonthRow extends StatelessWidget {
  const _MonthRow({required this.month});

  final FeeMonth month;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final outstanding = month.outstanding ?? 0;
    final lines = [
      if (month.paidOn != null)
        l.paidOn(Fmt.date(month.paidOn))
      else if (month.dueDate != null)
        l.dueOn(Fmt.date(month.dueDate)),
      if ((month.paid ?? 0) > 0 && outstanding > 0) l.paidAmount(Fmt.money(month.paid)),
      if ((month.discount ?? 0) > 0) l.discountAmount(Fmt.money(month.discount)),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(month.label ?? month.month ?? '', style: context.text.titleSmall),
                const SizedBox(height: 4),
                StatusChip(
                  label: localizedFeeStatus(context, month.status),
                  style: feeStatusStyle(month.status),
                  dense: true,
                ),
                if (lines.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(lines.join(' · '), style: context.text.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Fmt.money(outstanding > 0 ? outstanding : month.amount),
                style: context.text.titleMedium?.copyWith(
                  color: outstanding > 0 && month.isDue ? BrandColors.danger : null,
                ),
              ),
              if (outstanding > 0 && (month.amount ?? 0) != outstanding)
                Text(l.ofAmount(Fmt.money(month.amount)), style: context.text.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
