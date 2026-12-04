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
import '../../../design/components/highlight.dart';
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
      ReachedHomeKind.notApplicable ||
      ReachedHomeKind.missed ||
      ReachedHomeKind.unknown => _QuietLine(state: s, onHistory: widget.onHistory),
    };
    // Pending -> confirmed cross-fades instead of jumping.
    return AnimatedSwitcher(
      duration: Motion.of(context, Motion.slow),
      switchInCurve: Motion.standard,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
      child: card,
    );
  }
}

/// Top line of the band: shield, "Reached Home", History.
class _Header extends StatelessWidget {
  const _Header({required this.color, required this.onHistory});

  final Color color;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.shield_rounded, color: color, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            context.l10n.reachedHomeLabel,
            style: context.text.labelLarge?.copyWith(color: color),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        _HistoryLink(onTap: onHistory, color: color),
      ],
    );
  }
}

/// The evening as one ink band: what is happening, the journey from class to
/// home, and the one action. Every live state (waiting, not yet, home) uses it.
class _Band extends StatelessWidget {
  const _Band({super.key, required this.state, required this.onHistory, required this.children, this.alarm = false});

  final ReachedHomeState state;
  final VoidCallback onHistory;
  final List<Widget> children;

  /// Overdue: a red edge, so the band reads as urgent even at a glance.
  final bool alarm;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.inkBand,
        borderRadius: BorderRadius.circular(Radii.hero),
        border: alarm ? Border.all(color: p.red, width: 2) : null,
        boxShadow: p.isDark ? null : AppSurface.softShadow(p),
      ),
      padding: const EdgeInsets.fromLTRB(20, 6, 8, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(color: p.onInkBand.withValues(alpha: 0.78), onHistory: onHistory),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ],
      ),
    );
  }
}

/// Main line of the band, in the condensed display cut.
class _Headline extends StatelessWidget {
  const _Headline(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: context.text.headlineSmall?.copyWith(color: context.palette.onInkBand, height: 1.1)),
  );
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
    final soft = p.onInkBand.withValues(alpha: 0.72);

    return _Band(
      key: ValueKey(overdue ? 'rh-overdue' : 'rh-pending'),
      state: state,
      onHistory: onHistory,
      alarm: overdue,
      children: [
        _Headline(l.hasReachedHome(name)),
        if (ended != null) ...[
          const SizedBox(height: 4),
          Text(
            state.earlyOutTime != null ? l.earlyOutAt(Fmt.time(ended)) : l.tuitionEndedAt(Fmt.time(ended)),
            style: context.text.bodyMedium?.copyWith(color: soft),
          ),
        ],
        if (overdue) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: p.red, borderRadius: BorderRadius.circular(Radii.pill)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.priority_high_rounded, size: 16, color: Colors.white),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(l.pastUsualTime, style: context.text.labelLarge?.copyWith(color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 22),
        JourneyTrack(state: state),
        const SizedBox(height: 22),
        SizedBox(
          height: 60,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: p.safety,
              foregroundColor: p.onSafety,
              disabledBackgroundColor: p.safety.withValues(alpha: 0.55),
              disabledForegroundColor: p.onSafety,
              textStyle: context.text.titleLarge?.copyWith(fontSize: 21),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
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
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: p.onSafety),
                    )
                  : Row(
                      key: const ValueKey('idle'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(child: Text(l.reachedHomeButton, overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 10),
                        const Icon(Icons.check_circle_rounded, size: 22),
                      ],
                    ),
            ),
          ),
        ),
      ],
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
    final soft = p.onInkBand.withValues(alpha: 0.72);
    return _Band(
      key: const ValueKey('rh-not-yet'),
      state: state,
      onHistory: onHistory,
      children: [
        Text(
          state.message ?? l.reachedHomeNotYet(name),
          style: context.text.titleMedium?.copyWith(color: p.onInkBand, height: 1.35),
        ),
        if (rem != null && !rem.isNegative) ...[
          const SizedBox(height: 4),
          Text(_countdown(context, rem), style: context.text.bodyMedium?.copyWith(color: soft)),
        ],
        const SizedBox(height: 22),
        JourneyTrack(state: state),
        const SizedBox(height: 22),
        SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: null,
            style: FilledButton.styleFrom(
              disabledBackgroundColor: p.onInkBand.withValues(alpha: 0.08),
              disabledForegroundColor: p.onInkBand.withValues(alpha: 0.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
            ),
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
      ],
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
    return _Band(
      key: const ValueKey('rh-confirmed'),
      state: state,
      onHistory: onHistory,
      children: [
        Row(
          children: [
            const _SuccessCheck(),
            const SizedBox(width: 12),
            Expanded(child: _Headline(message)),
          ],
        ),
        if (state.locationCheck != null) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: LocationBadge(check: state.locationCheck!, onBand: true),
          ),
        ],
        const SizedBox(height: 22),
        JourneyTrack(state: state),
      ],
    );
  }
}

/// Class started -> class ended -> home, as three stops on one line.
///
/// The line fills in through the evening: solid while it is behind the child,
/// dashed in the highlighter yellow while the family is waiting (red once
/// overdue), mint once they are home, with the minutes it took marked on it.
class JourneyTrack extends StatelessWidget {
  const JourneyTrack({super.key, required this.state});

  final ReachedHomeState state;

  /// 0 nothing yet, 1 class going on, 2 class over / on the way, 3 home.
  int get stage => switch (state.kind) {
    ReachedHomeKind.confirmed => 3,
    ReachedHomeKind.pending || ReachedHomeKind.overdue => 2,
    _ => state.classStartedAt != null ? 1 : 0,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final start = state.classStartedAt != null
        ? Fmt.timeOfInstant(state.classStartedAt)
        : (state.tuitionStartTime != null ? Fmt.time(state.tuitionStartTime) : null);
    // Before the class is over, the timetable's end time is only a plan:
    // the stop stays empty until it really ends.
    final end = stage < 2
        ? null
        : (state.classEndedAt != null && state.earlyOutTime == null
              ? Fmt.timeOfInstant(state.classEndedAt)
              : (state.endedAt != null ? Fmt.time(state.endedAt) : null));
    final home = state.confirmedAt != null ? Fmt.timeOfInstant(state.confirmedAt) : null;
    final minutes = stage == 3 ? state.minutesAfterEnd : null;
    final waiting = state.kind == ReachedHomeKind.overdue ? p.red : p.highlighter;

    final timeStyle = context.text.titleMedium?.copyWith(
      fontFamily: Fonts.display,
      fontWeight: FontWeight.w700,
      fontSize: 17,
      color: p.onInkBand,
    );
    final labelStyle = context.text.labelSmall?.copyWith(color: p.onInkBand.withValues(alpha: 0.62));

    Widget stop(String? time, String label, CrossAxisAlignment align, TextAlign textAlign) => Expanded(
      child: Column(
        crossAxisAlignment: align,
        children: [
          Text(time ?? '–', style: timeStyle, textAlign: textAlign, maxLines: 1),
          Text(label, style: labelStyle, textAlign: textAlign),
        ],
      ),
    );

    return Semantics(
      label: l.journeySemantics(start ?? l.journeyNotYet, end ?? l.journeyNotYet, home ?? l.journeyNotYet),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The minutes to get home sit on the last stretch, highlighted.
          if (minutes != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Align(
                alignment: const Alignment(0.5, 0),
                child: Highlight(
                  full: true,
                  child: Text(
                    l.minutesShort(minutes),
                    style: timeStyle?.copyWith(color: p.onHighlighter, fontSize: 21, height: 1.15),
                  ),
                ),
              ),
            ),
          SizedBox(
            height: 18,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Motion.of(context, Motion.reveal),
              curve: Motion.emphasized,
              builder: (context, t, _) => CustomPaint(
                painter: _TrackPainter(
                  stage: stage,
                  reveal: t,
                  line: p.onInkBand,
                  faint: p.onInkBand.withValues(alpha: 0.18),
                  waiting: waiting,
                  home: p.safety,
                  band: p.inkBand,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              stop(start, l.journeyStarted, CrossAxisAlignment.start, TextAlign.start),
              stop(end, l.journeyEnded, CrossAxisAlignment.center, TextAlign.center),
              stop(home ?? (stage == 2 ? '?' : null), l.journeyHome, CrossAxisAlignment.end, TextAlign.end),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrackPainter extends CustomPainter {
  const _TrackPainter({
    required this.stage,
    required this.reveal,
    required this.line,
    required this.faint,
    required this.waiting,
    required this.home,
    required this.band,
  });

  final int stage;
  final double reveal;
  final Color line;
  final Color faint;
  final Color waiting;
  final Color home;
  final Color band;

  static const _r = 7.0;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final a = Offset(_r, y);
    final b = Offset(size.width / 2, y);
    final c = Offset(size.width - _r, y);
    final stroke = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // Base line, then what has happened drawn over it, left to right.
    canvas.drawLine(a, c, stroke..color = faint);
    final end = a.dx + (c.dx - a.dx) * reveal;
    void solid(Offset from, Offset to, Color color) {
      if (end <= from.dx) return;
      canvas.drawLine(from, Offset(to.dx.clamp(from.dx, end), y), stroke..color = color);
    }

    void dashed(Offset from, Offset to, Color color) {
      for (var x = from.dx + 4; x < to.dx - 4 && x < end; x += 10) {
        canvas.drawLine(Offset(x, y), Offset((x + 5).clamp(x, to.dx - 4), y), stroke..color = color);
      }
    }

    if (stage >= 2) {
      solid(a, b, line);
    } else if (stage == 1) {
      dashed(a, b, waiting);
    }
    if (stage == 3) {
      solid(b, c, home);
    } else if (stage == 2) {
      dashed(b, c, waiting);
    }

    // Stops: filled when passed, a ring when it is the next one, faint otherwise.
    void stop(Offset o, {required bool passed, required bool next, Color? fill}) {
      if (o.dx > end + _r) return;
      if (passed) {
        canvas.drawCircle(o, _r, Paint()..color = fill ?? line);
      } else {
        canvas.drawCircle(o, _r, Paint()..color = band);
        canvas.drawCircle(
          o,
          _r - 1.5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = next ? waiting : faint,
        );
      }
    }

    stop(a, passed: stage >= 1, next: stage == 0);
    stop(b, passed: stage >= 2, next: stage == 1);
    stop(c, passed: stage == 3, next: stage == 2, fill: home);
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.stage != stage || old.reveal != reveal || old.waiting != waiting || old.line != line;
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
                decoration: BoxDecoration(
                  color: p.green.withValues(alpha: 0.18 * halo),
                  shape: BoxShape.circle,
                ),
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
                icon: state.kind == ReachedHomeKind.missed
                    ? Icons.history_toggle_off_rounded
                    : Icons.event_busy_rounded,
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
        children: [Text(context.l10n.history), const Icon(Icons.chevron_right_rounded, size: 18)],
      ),
    );
  }
}

/// "At home" / "Away from home" / ... badge.
class LocationBadge extends StatelessWidget {
  const LocationBadge({super.key, required this.check, this.onBand = false});

  final String check;

  /// On the ink band: mint (or amber) text on a translucent chip, since the
  /// paper chip colours vanish on navy.
  final bool onBand;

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
    if (onBand) {
      final p = context.palette;
      final tone = switch (style) {
        StatusStyle.success => p.safety,
        StatusStyle.warning => p.highlighter,
        _ => p.onInkBand.withValues(alpha: 0.75),
      };
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: tone.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(Radii.pill),
          border: Border.all(color: tone.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: tone),
            const SizedBox(width: 4),
            Flexible(
              child: Text(label, style: context.text.labelMedium?.copyWith(color: tone)),
            ),
          ],
        ),
      );
    }
    return StatusChip(label: label, style: style, icon: icon, dense: true);
  }
}
