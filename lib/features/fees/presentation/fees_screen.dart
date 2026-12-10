import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/data/child.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
import '../../../design/animations/entrance.dart';
import '../../../design/components/highlight.dart';
import '../../../design/components/progress_ring.dart';
import '../../../design/components/surfaces.dart';
import '../../home/application/children.dart';
import '../application/fee_payment.dart';
import '../application/fees_providers.dart';
import '../data/fees_models.dart';
import 'pay_sheet.dart';
import 'receipt_tile.dart';

class FeesScreen extends ConsumerWidget {
  const FeesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.palette;
    final child = ref.watch(selectedChildProvider);
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Spacing.sm),
        Entrance(
          child: Row(
            children: [
              IconBadge(icon: Icons.account_balance_wallet_rounded, hue: p.green, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(header: true, child: Text(l.tabFees, style: context.text.headlineMedium)),
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.md),
        const Entrance(index: 1, child: ChildSwitcher()),
      ],
    );
    if (child == null) {
      return SafeArea(
        bottom: false,
        child: _Constrained(
          child: ListView(padding: const EdgeInsets.all(Spacing.screen), children: [header]),
        ),
      );
    }
    return SafeArea(
      bottom: false,
      child: _Constrained(
        child: CachedBody<FeesData>(
          value: ref.watch(feesProvider(child.id)),
          onRefresh: () => ref.read(feesProvider(child.id).notifier).refresh(),
          header: header,
          loading: const ShimmerLoader(blocks: [200, 64, 64, 64]),
          builder: (context, d) => [
            // Switching child cross-fades the fees; their entrance plays once per child.
            AnimatedSwitcher(
              duration: Motion.of(context, Motion.normal),
              child: KeyedSubtree(
                key: ValueKey(child.id),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _content(context, child, d)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, Child child, FeesData d) {
    final l = context.l10n;
    final onPay = onlinePaymentSupported && d.onlinePayment.canPay
        ? () => startFeePayment(context, child: child, data: d)
        : null;
    final groups = {
      for (final g in FeeGroup.values)
        g: [
          for (final m in d.months)
            if (m.group == g) m,
        ],
    };
    final items = <Widget>[
      _SummaryCard(data: d, onPay: d.onlinePayment.isYearly ? null : onPay),
      if (d.yearlyPlan != null) ...[
        const SizedBox(height: Spacing.md),
        _YearlyPlanCard(plan: d.yearlyPlan!, onPay: d.onlinePayment.isYearly ? onPay : null),
      ],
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
        EmptyState(message: l.noFeeMonths, icon: Icons.receipt_long_rounded),
      ],
      SectionHeader(
        l.receipts,
        trailing: d.recentReceipts.isEmpty
            ? null
            : TextButton(onPressed: () => context.push(Routes.receipts), child: Text(l.seeAll)),
      ),
      if (d.recentReceipts.isEmpty)
        EmptyState(message: l.noReceipts, icon: Icons.receipt_long_rounded)
      else
        for (final r in d.recentReceipts) ...[ReceiptTile(receipt: r), const SizedBox(height: Spacing.sm)],
    ];
    // Spacers take no stagger step; everything else fades in after the header.
    var index = 2;
    return [
      for (final item in items)
        if (item is SizedBox) item else Entrance(index: index++, child: item),
    ];
  }
}

/// Keeps content to a readable width on tablets and the web.
class _Constrained extends StatelessWidget {
  const _Constrained({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Spacing.maxContentWidth),
        child: child,
      ),
    );
  }
}

/// Share of the year's fees settled, 0–1, or null when it cannot be told.
/// The yearly plan's amounts when there is one, otherwise the months settled.
double? yearPaidRatio(FeesData d) {
  final plan = d.yearlyPlan;
  final amount = plan?.amount;
  if (plan != null && amount != null && amount > 0 && plan.pending != null) {
    return ((amount - plan.pending!) / amount).clamp(0.0, 1.0);
  }
  if (d.months.isEmpty) return null;
  final settled = d.months.where((m) => feeStatusStyle(m.status) == StatusStyle.success).length;
  return settled / d.months.length;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.data, this.onPay});

  final FeesData data;

  /// Set when the parent can pay online for something.
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final due = data.dueNow > 0;
    final ratio = yearPaidRatio(data);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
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
                    AnimatedSwitcher(
                      duration: Motion.of(context, Motion.normal),
                      layoutBuilder: (current, previous) =>
                          Stack(alignment: Alignment.topLeft, children: [...previous, ?current]),
                      child: due
                          // The figure a parent opens Fees for, under the highlighter
                          // (the screen's one highlight). The overdue chip below
                          // carries the urgency, so the amount stays ink.
                          ? Padding(
                              key: const ValueKey('due'),
                              padding: const EdgeInsets.only(top: 2),
                              child: Highlight(
                                child: Text(
                                  Fmt.money(data.dueNow),
                                  style: context.text.displaySmall?.copyWith(color: p.onHighlighter),
                                ),
                              ),
                            )
                          : Column(
                              key: const ValueKey('paid'),
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.allPaid, style: context.text.displaySmall?.copyWith(color: p.ink(p.green))),
                                const SizedBox(height: 2),
                                Text(
                                  l.feesAllPaidNote,
                                  style: context.text.bodySmall?.copyWith(color: p.textSecondary),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Spacing.sm),
              if (!due) const _PaidStamp() else if (ratio != null) _YearRing(ratio: ratio),
            ],
          ),
          if (data.overdueMonths > 0) ...[
            const SizedBox(height: 8),
            StatusChip(label: l.monthsOverdue(data.overdueMonths), style: StatusStyle.danger),
          ],
          if (due || onPay != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.storefront_rounded, size: 18, color: p.textSecondary),
                const SizedBox(width: 6),
                Expanded(child: Text(onPay != null ? l.payOrAtOffice : l.payAtOffice, style: context.text.bodySmall)),
              ],
            ),
          ],
          if (onPay != null) ...[
            const SizedBox(height: Spacing.md),
            if (due)
              FilledButton.icon(onPressed: onPay, icon: const Icon(Icons.payments_rounded), label: Text(l.payNow))
            else
              OutlinedButton.icon(
                onPressed: onPay,
                icon: const Icon(Icons.event_available_rounded),
                label: Text(l.payInAdvance),
              ),
          ],
          if (!due && ratio != null) ...[const SizedBox(height: Spacing.md), _YearBar(ratio: ratio)],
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
          InfoRow(label: l.monthlyFee, value: data.monthlyFee == null ? null : Fmt.money(data.monthlyFee)),
          InfoRow(label: l.dueDay, value: data.dueDay == null ? null : l.dueOnDay(Fmt.ordinal(data.dueDay!))),
          InfoRow(label: l.academicYear, value: data.academicYear),
        ],
      ),
    );
  }
}

/// The year's fees settled, as a ring with the percentage inside.
class _YearRing extends StatelessWidget {
  const _YearRing({required this.ratio});

  final double ratio;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final percent = Fmt.percent((ratio * 100).roundToDouble());
    return Semantics(
      label: l.feesYearPaidSemantics(percent),
      excludeSemantics: true,
      child: Column(
        children: [
          ProgressRing(
            value: ratio,
            size: 64,
            stroke: 6,
            color: p.green,
            trackColor: p.tint(p.green),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  percent,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: Fonts.display,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: p.ink(p.green),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 84),
            child: Text(
              l.feesYearPaid,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall?.copyWith(color: p.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// With nothing due the stamp takes the ring's place; the year's share
/// moves below as a bar.
class _YearBar extends StatelessWidget {
  const _YearBar({required this.ratio});

  final double ratio;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final percent = Fmt.percent((ratio * 100).roundToDouble());
    return Semantics(
      label: l.feesYearPaidSemantics(percent),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.feesYearPaid, style: context.text.labelMedium)),
              Text(percent, style: context.text.labelMedium?.copyWith(color: p.ink(p.green))),
            ],
          ),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: ratio),
            duration: Motion.of(context, Motion.reveal),
            curve: Motion.emphasized,
            builder: (context, v, _) => ProgressBar(value: v, color: p.green, height: 6),
          ),
        ],
      ),
    );
  }
}

/// A rubber "paid" stamp that lands with a little bounce: a double ring,
/// a tick and a few flecks of ink, all in the Fees green.
class _PaidStamp extends StatelessWidget {
  const _PaidStamp();

  static const _size = 76.0;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final stamp = CustomPaint(
      size: const Size.square(_size),
      painter: _StampPainter(ink: p.green, fleck: p.highlighter),
    );
    return ExcludeSemantics(
      child: !Motion.enabled(context)
          ? stamp
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Motion.slow * 2,
              curve: Motion.spring,
              builder: (context, t, child) => Opacity(
                opacity: t.clamp(0.0, 1.0),
                child: Transform.scale(scale: 1.4 - 0.4 * t, child: child),
              ),
              child: stamp,
            ),
    );
  }
}

class _StampPainter extends CustomPainter {
  const _StampPainter({required this.ink, required this.fleck});

  final Color ink;
  final Color fleck;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-0.2);

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = ink.withValues(alpha: 0.9);
    canvas.drawCircle(Offset.zero, r - 6, stroke..strokeWidth = 3);
    canvas.drawCircle(Offset.zero, r - 12, stroke..strokeWidth = 1.2);
    canvas.drawCircle(Offset.zero, r - 14, Paint()..color = ink.withValues(alpha: 0.1));

    // Dots round the band between the rings, like a stamp's border.
    final dots = Paint()..color = ink.withValues(alpha: 0.55);
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi * 2 / 16;
      canvas.drawCircle(Offset(math.cos(a), math.sin(a)) * (r - 9), 0.9, dots);
    }

    // The tick.
    final s = r * 0.42;
    canvas.drawPath(
      Path()
        ..moveTo(-s * 0.95, s * 0.05)
        ..lineTo(-s * 0.25, s * 0.7)
        ..lineTo(s * 1.0, -s * 0.65),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = ink,
    );
    canvas.restore();

    // A few flecks thrown off the stamp.
    for (final (dx, dy, rad, color) in [
      (0.92, 0.12, 2.6, fleck),
      (0.06, 0.2, 2.0, ink.withValues(alpha: 0.6)),
      (0.84, 0.9, 1.8, ink.withValues(alpha: 0.6)),
      (0.14, 0.88, 2.4, fleck),
    ]) {
      canvas.drawCircle(Offset(size.width * dx, size.height * dy), rad, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_StampPainter old) => old.ink != ink || old.fleck != fleck;
}

class _YearlyPlanCard extends StatelessWidget {
  const _YearlyPlanCard({required this.plan, this.onPay});

  final YearlyPlan plan;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(icon: Icons.event_repeat_rounded, hue: p.green, size: 32),
              const SizedBox(width: 10),
              Expanded(child: Text(l.yearlyPlan, style: context.text.titleMedium)),
            ],
          ),
          InfoRow(label: l.planAmount, value: Fmt.money(plan.amount)),
          InfoRow(label: l.pending, value: Fmt.money(plan.pending)),
          for (final pay in plan.payments) InfoRow(label: Fmt.date(pay.date), value: Fmt.money(pay.amount)),
          if (onPay != null) ...[
            const SizedBox(height: Spacing.md),
            FilledButton.icon(onPressed: onPay, icon: const Icon(Icons.payments_rounded), label: Text(l.payNow)),
          ],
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
    final p = context.palette;
    final outstanding = month.outstanding ?? 0;
    final late = month.daysLate;
    final overdue = month.daysOverdue();
    final lines = [
      if (month.paidOn != null)
        l.paidOn(Fmt.date(month.paidOn))
      else if (month.dueDate != null)
        l.dueOn(Fmt.date(month.dueDate)),
      if ((month.paid ?? 0) > 0 && outstanding > 0) l.paidAmount(Fmt.money(month.paid)),
      if ((month.discount ?? 0) > 0) l.discountAmount(Fmt.money(month.discount)),
    ];
    final row = Padding(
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
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    // An overdue month says how long it has waited in its own
                    // chip; a part-paid one keeps its status and adds the days.
                    if (overdue == 0 || month.status != 'Overdue')
                      StatusChip(
                        label: localizedFeeStatus(context, month.status),
                        style: feeStatusStyle(month.status),
                        dense: true,
                      ),
                    if (overdue > 0)
                      StatusChip(
                        label: l.overdueByDays(overdue),
                        style: StatusStyle.danger,
                        icon: Icons.warning_amber_rounded,
                        dense: true,
                      ),
                    if (late > 0)
                      StatusChip(
                        label: l.paidLateDays(late),
                        style: StatusStyle.danger,
                        icon: Icons.schedule_rounded,
                        dense: true,
                      ),
                  ],
                ),
                if (lines.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    lines.join(' · '),
                    style: context.text.bodySmall?.copyWith(color: p.textPrimary, fontWeight: FontWeight.w500),
                  ),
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
                style: context.text.titleMedium?.copyWith(color: outstanding > 0 && month.isDue ? p.ink(p.red) : null),
              ),
              if (outstanding > 0 && (month.amount ?? 0) != outstanding)
                Text(l.ofAmount(Fmt.money(month.amount)), style: context.text.bodySmall),
            ],
          ),
        ],
      ),
    );
    if (late == 0 && overdue == 0) return row;
    // A late or overdue payment gets the teacher's red-pen mark in the margin
    // and a faint red wash, so it stands out in its list.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.tint(p.red),
        border: Border(left: BorderSide(color: p.red, width: 4)),
      ),
      child: row,
    );
  }
}
