import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/data/child.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/components/highlight.dart';
import '../../../design/components/surfaces.dart';
import '../application/fee_payment.dart';
import '../data/fees_models.dart';
import 'fees_screen.dart' show localizedFeeStatus;
import 'receipt_tile.dart';

/// Opens the pay sheet, runs the payment and tells the parent how it went.
Future<void> startFeePayment(BuildContext context, {required Child child, required FeesData data}) async {
  final outcome = await showModalBottomSheet<PayOutcome>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _PaySheet(child: child, data: data),
  );
  if (outcome == null || !context.mounted) return;
  final l = context.l10n;
  switch (outcome) {
    case PayCancelled():
      context.showSnack(l.payCancelled);
    case PayFailed(:final message):
      context.showSnack(message ?? l.payFailed, error: true);
    case PaySucceeded() || PayReceived():
      await showDialog<void>(
        context: context,
        builder: (_) => _ResultDialog(outcome: outcome),
      );
  }
}

class _PaySheet extends ConsumerStatefulWidget {
  const _PaySheet({required this.child, required this.data});

  final Child child;
  final FeesData data;

  @override
  ConsumerState<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends ConsumerState<_PaySheet> {
  late final List<FeeMonth> _months = widget.data.payableMonths;

  /// How many of [_months] are chosen: always the oldest ones, in order.
  late int _count = _initialCount();

  bool _busy = false;

  bool get _yearly => widget.data.onlinePayment.isYearly;

  int _initialCount() {
    final due = _months.where((m) => m.isDue).length;
    return due > 0 ? due : (_months.isEmpty ? 0 : 1);
  }

  double get _total => _yearly
      ? widget.data.onlinePayment.yearlyAmount ?? 0
      : _months.take(_count).fold(0.0, (sum, m) => sum + (m.outstanding ?? 0));

  /// Ticking a month brings every earlier one with it; unticking drops the later ones.
  void _toggle(int i) => setState(() => _count = i < _count ? i : i + 1);

  Future<void> _pay() async {
    final colour = context.palette.inkBand;
    setState(() => _busy = true);
    PayOutcome outcome;
    try {
      outcome = await ref
          .read(feePaymentProvider)
          .pay(
            student: widget.child.id,
            months: [for (final m in _months.take(_count)) ?m.label],
            themeColor: '#${(colour.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
          );
    } on ApiException catch (e) {
      if (!mounted) return;
      outcome = PayFailed(context.errorText(e));
    } catch (_) {
      outcome = const PayFailed();
    }
    if (mounted) Navigator.of(context).pop(outcome);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final total = _total;
    return PopScope(
      canPop: !_busy,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, Spacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.payFeesTitle, style: context.text.headlineSmall),
              const SizedBox(height: 2),
              Text(
                widget.child.name ?? widget.child.id,
                style: context.text.bodyMedium?.copyWith(color: p.textSecondary),
              ),
              const SizedBox(height: Spacing.md),
              Flexible(
                child: AppCard(
                  padding: EdgeInsets.zero,
                  child: _yearly
                      ? Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(child: Text(l.payYearlyBalance, style: context.text.titleSmall)),
                              Text(Fmt.money(total), style: context.text.titleMedium),
                            ],
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: _months.length,
                          separatorBuilder: (_, _) => const Divider(height: 1, indent: 16, endIndent: 16),
                          itemBuilder: (context, i) => _MonthTick(
                            month: _months[i],
                            selected: i < _count,
                            onTap: _busy ? null : () => _toggle(i),
                          ),
                        ),
                ),
              ),
              if (!_yearly && _months.length > 1) ...[
                const SizedBox(height: 8),
                Text(l.payChooseMonths, style: context.text.bodySmall?.copyWith(color: p.textSecondary)),
              ],
              const SizedBox(height: Spacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: Text(l.payTotal, style: context.text.labelLarge)),
                  // The sheet's one highlight: what will leave the account.
                  Highlight(
                    child: Text(Fmt.money(total), style: context.text.headlineMedium?.copyWith(color: p.onHighlighter)),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.md),
              FilledButton.icon(
                onPressed: _busy || total < 1 ? null : _pay,
                icon: _busy
                    ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.4))
                    : const Icon(Icons.lock_rounded, size: 20),
                label: Text(l.payAmount(Fmt.money(total))),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.verified_user_rounded, size: 16, color: p.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(l.paySecureNote, style: context.text.bodySmall?.copyWith(color: p.textSecondary)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthTick extends StatelessWidget {
  const _MonthTick({required this.month, required this.selected, required this.onTap});

  final FeeMonth month;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final outstanding = month.outstanding ?? 0;
    final advance = !month.isDue;
    return Semantics(
      checked: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 16, 6),
          child: Row(
            children: [
              Checkbox(value: selected, onChanged: onTap == null ? null : (_) => onTap!()),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(month.label ?? month.month ?? '', style: context.text.titleSmall),
                    const SizedBox(height: 3),
                    StatusChip(
                      label: advance ? l.payAdvanceTag : localizedFeeStatus(context, month.status),
                      style: advance ? StatusStyle.info : feeStatusStyle(month.status),
                      dense: true,
                    ),
                  ],
                ),
              ),
              Text(
                Fmt.money(outstanding),
                style: context.text.titleMedium?.copyWith(
                  color: selected ? null : p.textSecondary,
                  decoration: selected ? null : TextDecoration.lineThrough,
                  decorationColor: p.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultDialog extends StatelessWidget {
  const _ResultDialog({required this.outcome});

  final PayOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final (title, body, receipt, hue) = switch (outcome) {
      PaySucceeded(:final receipt) => (
        l.paySuccessTitle,
        l.paySuccessBody(Fmt.money(receipt.amount)),
        receipt,
        p.green,
      ),
      PayReceived(:final amount, :final needsOffice) => (
        l.payReceivedTitle,
        needsOffice ? l.payReceivedOfficeBody(Fmt.money(amount)) : l.payReceivedBody(Fmt.money(amount)),
        null,
        needsOffice ? p.blue : p.green,
      ),
      _ => (l.payFailed, '', null, p.red),
    };
    return AlertDialog(
      icon: IconBadge(icon: Icons.check_rounded, hue: hue, size: 48),
      title: Text(title, textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(body, textAlign: TextAlign.center),
          if (receipt != null) ...[const SizedBox(height: Spacing.md), ReceiptTile(receipt: receipt)],
        ],
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.ok))],
    );
  }
}
