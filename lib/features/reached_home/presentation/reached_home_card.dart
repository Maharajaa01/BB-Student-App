import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ist.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/components/surfaces.dart';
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
    final card = switch (s.kind) {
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
    // Pending -> confirmed cross-fades instead of jumping.
    return AnimatedSwitcher(
      duration: Motion.of(context, Motion.slow),
      switchInCurve: Motion.standard,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      child: card,
    );
  }
}

/// Top line shared by every state: icon, "Reached Home", History.
class _Header extends StatelessWidget {
  const _Header({required this.icon, required this.color, required this.onHistory});

  final IconData icon;
  final Color color;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            context.l10n.reachedHomeLabel,
            style: context.text.labelLarge?.copyWith(color: color, letterSpacing: 0.2),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        _HistoryLink(onTap: onHistory, color: color),
      ],
    );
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
    final p = context.palette;
    final overdue = state.kind == ReachedHomeKind.overdue;
    final ended = state.endedAt;
    // Light: fresh mint. Dark: deep teal, so no bright slab glows at night.
    final ink = p.isDark ? p.textPrimary : p.onSafety;
    final gradient = p.isDark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF123D35), Color(0xFF0F2A3A)],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFC4F5DC), Color(0xFFD6F0FA)],
          );
    final buttonBg = p.isDark ? p.safety : p.textPrimary;
    final buttonFg = p.isDark ? p.onSafety : Colors.white;

    return Container(
      key: ValueKey(overdue ? 'rh-overdue' : 'rh-pending'),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(
          color: overdue ? p.red : p.safetyDeep.withValues(alpha: p.isDark ? 0.45 : 0.25),
          width: overdue ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: p.safetyDeep.withValues(alpha: p.isDark ? 0.10 : 0.16),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // A large, faint house behind the text: the card reads as "home" at a glance.
          Positioned(
            right: -20,
            top: 34,
            child: ExcludeSemantics(
              child: Icon(Icons.cottage_rounded, size: 120, color: ink.withValues(alpha: p.isDark ? 0.06 : 0.07)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 8, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(icon: Icons.shield_rounded, color: ink, onHistory: onHistory),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Semantics(
                    header: true,
                    child: Text(
                      l.hasReachedHome(name),
                      style: context.text.headlineSmall?.copyWith(color: ink, fontSize: 24, height: 1.2),
                    ),
                  ),
                ),
                if (ended != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.schedule_rounded, size: 16, color: ink.withValues(alpha: 0.7)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          state.earlyOutTime != null ? l.earlyOutAt(Fmt.time(ended)) : l.tuitionEndedAt(Fmt.time(ended)),
                          style: context.text.bodyMedium?.copyWith(color: ink.withValues(alpha: 0.8)),
                        ),
                      ),
                    ],
                  ),
                ],
                if (overdue) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: p.red.withValues(alpha: p.isDark ? 0.22 : 0.12),
                      borderRadius: BorderRadius.circular(Radii.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.priority_high_rounded, size: 16, color: p.ink(p.red)),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(l.pastUsualTime, style: context.text.labelLarge?.copyWith(color: p.ink(p.red))),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: buttonBg,
                        foregroundColor: buttonFg,
                        disabledBackgroundColor: buttonBg.withValues(alpha: 0.55),
                        disabledForegroundColor: buttonFg,
                        textStyle: context.text.titleMedium?.copyWith(fontSize: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md + 2)),
                      ),
                      onPressed: busy || !state.canConfirm
                          ? null
                          : () {
                              HapticFeedback.mediumImpact();
                              onConfirm();
                            },
                      child: AnimatedSwitcher(
                        duration: Motion.of(context, Motion.normal),
                        child: busy
                            ? SizedBox.square(
                                key: const ValueKey('busy'),
                                dimension: 24,
                                child: CircularProgressIndicator(strokeWidth: 2.5, color: buttonFg),
                              )
                            : Row(
                                key: const ValueKey('idle'),
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(child: Text(l.reachedHomeButton, overflow: TextOverflow.ellipsis)),
                                  const SizedBox(width: 10),
                                  Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: buttonFg.withValues(alpha: 0.16),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.check_rounded, size: 18),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ],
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
    final p = context.palette;
    final rem = remaining;
    return AppSurface(
      key: const ValueKey('rh-not-yet'),
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(icon: Icons.shield_outlined, color: p.textSecondary, onHistory: onHistory),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconBadge(icon: Icons.hourglass_top_rounded, hue: p.safetyDeep, size: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(state.message ?? l.reachedHomeNotYet(name), style: context.text.bodyLarge),
                      if (rem != null && !rem.isNegative) ...[
                        const SizedBox(height: 6),
                        Text(
                          _countdown(context, rem),
                          style: context.text.titleMedium?.copyWith(color: p.ink(p.safetyDeep)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: null,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(child: Text(l.reachedHomeButton, overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: 8),
                    const Icon(Icons.lock_clock_rounded, size: 20),
                  ],
                ),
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
    final p = context.palette;
    final time = state.confirmedAt;
    final message = state.message ?? (time != null ? l.reachedHomeAt(Fmt.timeOfInstant(time)) : l.reachedHomeLabel);
    final ink = p.isDark ? p.textPrimary : p.onSafety;
    return AppSurface(
      key: const ValueKey('rh-confirmed'),
      color: p.isDark ? const Color(0xFF10251F) : const Color(0xFFE3F8EC),
      borderColor: p.safetyDeep.withValues(alpha: p.isDark ? 0.4 : 0.22),
      padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
      child: Row(
        children: [
          const _SuccessCheck(),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: context.text.titleMedium?.copyWith(color: ink)),
                if (state.locationCheck != null) ...[
                  const SizedBox(height: 6),
                  LocationBadge(check: state.locationCheck!),
                ],
              ],
            ),
          ),
          _HistoryLink(onTap: onHistory, color: ink),
        ],
      ),
    );
  }
}

/// The green check pops in once, with a soft halo settling behind it.
class _SuccessCheck extends StatelessWidget {
  const _SuccessCheck();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.of(context, const Duration(milliseconds: 650)),
      builder: (context, t, _) {
        final pop = Curves.elasticOut.transform(t);
        final halo = Curves.easeOut.transform(t);
        return SizedBox.square(
          dimension: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 52 * (0.7 + 0.3 * halo),
                height: 52 * (0.7 + 0.3 * halo),
                decoration: BoxDecoration(color: p.green.withValues(alpha: 0.18 * halo), shape: BoxShape.circle),
              ),
              Transform.scale(
                scale: 0.4 + 0.6 * pop,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: p.isDark ? p.green : BrandColors.success, shape: BoxShape.circle),
                  child: Icon(Icons.check_rounded, color: p.isDark ? p.onSafety : Colors.white, size: 26),
                ),
              ),
            ],
          ),
        );
      },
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
    final p = context.palette;
    return AppSurface(
      key: const ValueKey('rh-quiet'),
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(
                icon: state.kind == ReachedHomeKind.missed ? Icons.history_toggle_off_rounded : Icons.event_busy_rounded,
                hue: p.textSecondary,
                size: 36,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  state.message ?? l.reachedHomeNothingToday,
                  style: context.text.bodyMedium?.copyWith(color: p.textSecondary),
                ),
              ),
              _HistoryLink(onTap: onHistory),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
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
        foregroundColor: color ?? context.palette.textSecondary,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        minimumSize: const Size(48, 48),
      ),
      onPressed: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.l10n.history),
          const Icon(Icons.chevron_right_rounded, size: 18),
        ],
      ),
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
