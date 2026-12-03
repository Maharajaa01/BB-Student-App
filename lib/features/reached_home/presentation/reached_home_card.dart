import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ist.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../data/reached_home_models.dart';

/// The hero card on Home. Pure: state in, callbacks out (widget-tested per state).
class ReachedHomeCard extends StatefulWidget {
  const ReachedHomeCard({
    super.key,
    required this.state,
    required this.childName,
    required this.onConfirm,
    required this.onHistory,
    this.busy = false,
    this.onOpened,
    this.now,
  });

  final ReachedHomeState state;
  final String childName;
  final VoidCallback onConfirm;
  final VoidCallback onHistory;
  final bool busy;

  /// Called once when a `not_yet` countdown reaches zero, to reload the state.
  final VoidCallback? onOpened;

  /// For tests.
  final DateTime Function()? now;

  @override
  State<ReachedHomeCard> createState() => _ReachedHomeCardState();
}

class _ReachedHomeCardState extends State<ReachedHomeCard> {
  Timer? _ticker;
  bool _openedFired = false;

  DateTime _now() => widget.now?.call() ?? Ist.clock();

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant ReachedHomeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.kind != widget.state.kind || oldWidget.state.availableFrom != widget.state.availableFrom) {
      _openedFired = false;
      _syncTicker();
    }
  }

  void _syncTicker() {
    _ticker?.cancel();
    if (widget.state.kind == ReachedHomeKind.notYet && widget.state.availableFrom != null) {
      _ticker = Timer.periodic(const Duration(seconds: 20), (_) {
        if (!mounted) return;
        final from = widget.state.availableFrom;
        if (from != null && !_now().isBefore(from) && !_openedFired) {
          _openedFired = true;
          widget.onOpened?.call();
        }
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return switch (s.kind) {
      ReachedHomeKind.pending || ReachedHomeKind.overdue => _AskCard(
          state: s,
          name: widget.childName,
          busy: widget.busy,
          onConfirm: widget.onConfirm,
          onHistory: widget.onHistory,
        ),
      ReachedHomeKind.notYet => _NotYetCard(
          state: s,
          name: widget.childName,
          remaining: s.availableFrom?.difference(_now()),
          onHistory: widget.onHistory,
        ),
      ReachedHomeKind.confirmed => _ConfirmedCard(state: s, onHistory: widget.onHistory),
      ReachedHomeKind.notApplicable || ReachedHomeKind.missed || ReachedHomeKind.unknown =>
        _QuietLine(state: s, onHistory: widget.onHistory),
    };
  }
}

class _AskCard extends StatelessWidget {
  const _AskCard({
    required this.state,
    required this.name,
    required this.busy,
    required this.onConfirm,
    required this.onHistory,
  });

  final ReachedHomeState state;
  final String name;
  final bool busy;
  final VoidCallback onConfirm;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final overdue = state.kind == ReachedHomeKind.overdue;
    final ended = state.endedAt;
    return Container(
      key: ValueKey(overdue ? 'rh-overdue' : 'rh-pending'),
      decoration: BoxDecoration(
        color: BrandColors.mint,
        borderRadius: BorderRadius.circular(Spacing.radius + 4),
        border: Border.all(color: overdue ? BrandColors.danger : BrandColors.mint, width: overdue ? 2 : 1),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.home_rounded, color: BrandColors.onMint),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.reachedHomeLabel,
                  style: context.text.labelLarge?.copyWith(color: BrandColors.onMint),
                ),
              ),
              _HistoryLink(onTap: onHistory, color: BrandColors.onMint),
            ],
          ),
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: Text(
              l.hasReachedHome(name),
              style: context.text.headlineSmall?.copyWith(color: BrandColors.onMint),
            ),
          ),
          if (ended != null) ...[
            const SizedBox(height: 4),
            Text(
              state.earlyOutTime != null ? l.earlyOutAt(Fmt.time(ended)) : l.tuitionEndedAt(Fmt.time(ended)),
              style: context.text.bodyMedium?.copyWith(color: BrandColors.onMint.withValues(alpha: 0.85)),
            ),
          ],
          if (overdue) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 18, color: BrandColors.danger),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.pastUsualTime,
                    style: context.text.labelLarge?.copyWith(color: BrandColors.danger),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: BrandColors.black,
                foregroundColor: BrandColors.white,
                disabledBackgroundColor: BrandColors.black.withValues(alpha: 0.6),
                disabledForegroundColor: BrandColors.white,
                textStyle: context.text.titleMedium?.copyWith(fontSize: 18),
              ),
              onPressed: busy || !state.canConfirm ? null : onConfirm,
              child: busy
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: BrandColors.white),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(child: Text(l.reachedHomeButton, overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 8),
                        const Icon(Icons.check_rounded),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotYetCard extends StatelessWidget {
  const _NotYetCard({required this.state, required this.name, required this.remaining, required this.onHistory});

  final ReachedHomeState state;
  final String name;
  final Duration? remaining;
  final VoidCallback onHistory;

  String _countdown(BuildContext context, Duration d) {
    final l = context.l10n;
    if (d.inMinutes < 1) return l.opensInLessThanMinute;
    final h = d.inHours;
    final m = d.inMinutes % 60;
    return h > 0 ? l.opensInHoursMinutes(h, m) : l.opensInMinutes(m);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rem = remaining;
    return AppCard(
      key: const ValueKey('rh-not-yet'),
      color: context.colors.surfaceContainerHigh,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.home_outlined, color: context.appColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(child: Text(l.reachedHomeLabel, style: context.text.labelLarge)),
              _HistoryLink(onTap: onHistory),
            ],
          ),
          const SizedBox(height: 12),
          Text(state.message ?? l.reachedHomeNotYet(name), style: context.text.bodyLarge),
          if (rem != null && !rem.isNegative) ...[
            const SizedBox(height: 8),
            Text(_countdown(context, rem), style: context.text.titleMedium),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(child: Text(l.reachedHomeButton, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 8),
                  const Icon(Icons.check_rounded),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmedCard extends StatelessWidget {
  const _ConfirmedCard({required this.state, required this.onHistory});

  final ReachedHomeState state;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final time = state.confirmedAt;
    final message = state.message ?? (time != null ? l.reachedHomeAt(Fmt.timeOfInstant(time)) : l.reachedHomeLabel);
    return AppCard(
      key: const ValueKey('rh-confirmed'),
      color: BrandColors.mint,
      borderColor: BrandColors.mint,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(color: BrandColors.success, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, color: BrandColors.white, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: context.text.titleMedium?.copyWith(color: BrandColors.onMint)),
                if (state.locationCheck != null) ...[
                  const SizedBox(height: 6),
                  LocationBadge(check: state.locationCheck!),
                ],
              ],
            ),
          ),
          _HistoryLink(onTap: onHistory, color: BrandColors.onMint),
        ],
      ),
    );
  }
}

/// No tap wanted today (holiday, missed, unknown): the reason, and the
/// Reached Home button shown disabled so parents always know where it is.
class _QuietLine extends StatelessWidget {
  const _QuietLine({required this.state, required this.onHistory});

  final ReachedHomeState state;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppCard(
      key: const ValueKey('rh-quiet'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                state.kind == ReachedHomeKind.missed ? Icons.history_toggle_off_rounded : Icons.event_busy_outlined,
                color: context.appColors.textSecondary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  state.message ?? l.reachedHomeNothingToday,
                  style: context.text.bodyMedium?.copyWith(color: context.appColors.textSecondary),
                ),
              ),
              _HistoryLink(onTap: onHistory),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(child: Text(l.reachedHomeButton, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 8),
                  const Icon(Icons.check_rounded),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryLink extends StatelessWidget {
  const _HistoryLink({required this.onTap, this.color});

  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(48, 48),
      ),
      onPressed: onTap,
      child: Text(context.l10n.history),
    );
  }
}

/// "At home" / "Away from home" / ... badge.
class LocationBadge extends StatelessWidget {
  const LocationBadge({super.key, required this.check});

  final String check;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (style, icon, label) = switch (check) {
      'At home' => (StatusStyle.success, Icons.location_on_rounded, l.locAtHome),
      'Away from home' => (StatusStyle.warning, Icons.wrong_location_rounded, l.locAway),
      'No phone location' => (StatusStyle.muted, Icons.location_disabled_rounded, l.locNoPhone),
      'Home not set' => (StatusStyle.muted, Icons.add_location_alt_outlined, l.locHomeNotSet),
      _ => (StatusStyle.muted, Icons.location_on_outlined, check),
    };
    return StatusChip(label: label, style: style, icon: icon, dense: true);
  }
}
