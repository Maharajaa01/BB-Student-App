import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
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
    if (widget.state.kind != ReachedHomeKind.notYet) return;
    if (widget.state.availableFrom != null) {
      _ticker = Timer.periodic(const Duration(seconds: 20), (_) {
        if (!mounted) return;
        final from = widget.state.availableFrom;
        if (from != null && !_now().isBefore(from) && !_openedFired) {
          _openedFired = true;
          widget.onOpened?.call();
        }
        setState(() {});
      });
    } else {
      // No opening time: the card waits for the academy to tap End Class, so
      // ask the server again every minute while it is on screen.
      _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
        if (mounted) widget.onOpened?.call();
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
      ReachedHomeKind.disabled => const SizedBox.shrink(),
      ReachedHomeKind.notApplicable ||
      ReachedHomeKind.missed ||
      ReachedHomeKind.unknown => _QuietLine(state: s, onHistory: widget.onHistory),
    };
    // Pending -> confirmed cross-fades and settles in with a small zoom.
    return AnimatedSwitcher(
      duration: Motion.of(context, Motion.slow),
      switchInCurve: Motion.standard,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: Tween<double>(begin: 0.96, end: 1).animate(animation), child: child),
      ),
      layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
      child: card,
    );
  }
}

/// How a live state looks: its sky (a deep gradient white text reads on),
/// the accent its status glows in, and the words for that status.
class _Tone {
  const _Tone({
    required this.colors,
    required this.accent,
    required this.icon,
    required this.status,
    this.pulse = false,
  });

  final List<Color> colors;
  final Color accent;
  final IconData icon;
  final String status;

  /// The status dot breathes while the family is waiting.
  final bool pulse;

  /// The middle of the gradient: what unpassed journey stops are filled with.
  Color get mid => colors[colors.length ~/ 2];

  // Deep enough in both themes for white text (WCAG AA) and the mint button.
  static _Tone of(BuildContext context, ReachedHomeKind kind) {
    final l = context.l10n;
    return switch (kind) {
      ReachedHomeKind.overdue => _Tone(
        colors: const [Color(0xFF1E1235), Color(0xFF3F1238), Color(0xFF64142F)],
        accent: _overdueAccent,
        icon: Icons.notification_important_rounded,
        status: l.rhStatusOverdue,
        pulse: true,
      ),
      ReachedHomeKind.notYet => _Tone(
        colors: const [Color(0xFF0B0B0B), Color(0xFF16161A), Color(0xFF292007)],
        accent: const Color(0xFFFFB902),
        icon: Icons.lock_clock_rounded,
        status: l.rhStatusLocked,
      ),
      ReachedHomeKind.confirmed => _Tone(
        colors: const [Color(0xFF04463A), Color(0xFF07614D), Color(0xFF0B7A5E)],
        accent: _mint,
        icon: Icons.verified_user_rounded,
        status: l.rhStatusSafe,
      ),
      _ => _Tone(
        colors: const [Color(0xFF083D4A), Color(0xFF0B5E57), Color(0xFF0F7A64)],
        accent: _mint,
        icon: Icons.shield_rounded,
        status: l.rhStatusWaiting,
        pulse: true,
      ),
    };
  }
}

const _mint = Color(0xFF7CF0C6);

/// Coral rather than the paper's red: it has to stand out on a dark sky.
const _overdueAccent = Color(0xFFFF7A8E);

/// Top line of the band: the state's icon, "Reached Home" with its status
/// under it, and History.
class _Header extends StatelessWidget {
  const _Header({required this.tone, required this.onHistory});

  final _Tone tone;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: tone.accent.withValues(alpha: 0.16),
            border: Border.all(color: tone.accent.withValues(alpha: 0.45)),
          ),
          child: Icon(tone.icon, color: tone.accent, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.reachedHomeLabel,
                style: context.text.labelLarge?.copyWith(color: p.onInkBand.withValues(alpha: 0.78)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                children: [
                  _StatusDot(color: tone.accent, pulse: tone.pulse),
                  const SizedBox(width: 6),
                  Flexible(
                    child: AnimatedSwitcher(
                      duration: Motion.of(context, Motion.normal),
                      child: Text(
                        tone.status,
                        key: ValueKey(tone.status),
                        style: context.text.labelMedium?.copyWith(color: tone.accent, fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _HistoryLink(onTap: onHistory, color: p.onInkBand.withValues(alpha: 0.86)),
      ],
    );
  }
}

/// A small status light that breathes while waiting (steady under reduced motion).
class _StatusDot extends StatefulWidget {
  const _StatusDot({required this.color, required this.pulse});

  final Color color;
  final bool pulse;

  @override
  State<_StatusDot> createState() => _StatusDotState();
}

class _StatusDotState extends State<_StatusDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _StatusDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.pulse && Motion.enabled(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 12,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeOut.transform(_c.value);
          return Stack(
            alignment: Alignment.center,
            children: [
              if (_c.isAnimating)
                Container(
                  width: 6 + 6 * t,
                  height: 6 + 6 * t,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(alpha: 0.5 * (1 - t)),
                  ),
                ),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The evening as one vivid band: what is happening, the journey from class
/// to home, and the one action. Every live state (waiting, late, not yet,
/// home) uses it, each in its own sky.
class _Band extends StatelessWidget {
  const _Band({super.key, required this.tone, required this.onHistory, required this.children, this.alarm = false});

  final _Tone tone;
  final VoidCallback onHistory;
  final List<Widget> children;

  /// Overdue: a glowing coral edge, so the band reads as urgent at a glance.
  final bool alarm;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final shape = BorderRadius.circular(Radii.hero);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: tone.colors),
        borderRadius: shape,
        border: alarm ? Border.all(color: _overdueAccent, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: (alarm ? _overdueAccent : tone.colors.last).withValues(alpha: p.isDark ? 0.28 : 0.34),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: CustomPaint(
          painter: _BandArtPainter(accent: tone.accent),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 8, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(tone: tone, onHistory: onHistory),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.only(left: 2, right: 10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Signal ripples spreading from a little house in the band's corner: the
/// "safe at home" mark, faint enough to sit behind text.
class _BandArtPainter extends CustomPainter {
  const _BandArtPainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width - 36, size.height * 0.34);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(centre, 26.0 * i, ring..color = Colors.white.withValues(alpha: 0.075 - i * 0.012));
    }
    // A soft glow in the accent, low left, so the gradient does not feel flat.
    canvas.drawCircle(
      Offset(size.width * 0.08, size.height * 1.02),
      size.width * 0.42,
      Paint()
        ..shader = RadialGradient(colors: [accent.withValues(alpha: 0.16), accent.withValues(alpha: 0)]).createShader(
          Rect.fromCircle(center: Offset(size.width * 0.08, size.height * 1.02), radius: size.width * 0.42),
        ),
    );
    // The house: roof and walls, with a lit door.
    const w = 26.0;
    final base = centre + const Offset(0, 10);
    final house = Path()
      ..moveTo(base.dx - w / 2, base.dy)
      ..lineTo(base.dx - w / 2, base.dy - w * 0.55)
      ..lineTo(base.dx, base.dy - w * 1.0)
      ..lineTo(base.dx + w / 2, base.dy - w * 0.55)
      ..lineTo(base.dx + w / 2, base.dy)
      ..close();
    canvas.drawPath(house, Paint()..color = Colors.white.withValues(alpha: 0.07));
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(base.dx - 4, base.dy - 11, 8, 11), const Radius.circular(2)),
      Paint()..color = accent.withValues(alpha: 0.30),
    );
  }

  @override
  bool shouldRepaint(_BandArtPainter old) => old.accent != accent;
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
    final tone = _Tone.of(context, state.kind);
    final ended = state.endedAt;
    final soft = p.onInkBand.withValues(alpha: 0.76);

    return _Band(
      key: ValueKey(overdue ? 'rh-overdue' : 'rh-pending'),
      tone: tone,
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
              decoration: BoxDecoration(color: _overdueAccent, borderRadius: BorderRadius.circular(Radii.pill)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.priority_high_rounded, size: 16, color: Color(0xFF3A0716)),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      l.pastUsualTime,
                      style: context.text.labelLarge?.copyWith(color: const Color(0xFF3A0716)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 22),
        JourneyTrack(state: state, surface: tone.mid),
        const SizedBox(height: 22),
        SizedBox(
          height: 60,
          child: DecoratedBox(
            // The one action glows, so it is the first thing the eye lands on.
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Radii.lg),
              boxShadow: busy || !state.canConfirm
                  ? null
                  : [BoxShadow(color: _mint.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 6))],
            ),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: p.isDark ? p.safety : const Color(0xFF9DF2CF),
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
    final tone = _Tone.of(context, state.kind);
    final rem = remaining;
    return _Band(
      key: const ValueKey('rh-not-yet'),
      tone: tone,
      onHistory: onHistory,
      children: [
        Text(
          state.message ?? l.reachedHomeNotYet(name),
          style: context.text.titleMedium?.copyWith(color: p.onInkBand, height: 1.35),
        ),
        if (rem != null && !rem.isNegative) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: tone.accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer_outlined, size: 15, color: tone.accent),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(_countdown(context, rem), style: context.text.labelLarge?.copyWith(color: tone.accent)),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 22),
        JourneyTrack(state: state, surface: tone.mid),
        const SizedBox(height: 22),
        SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: null,
            style: FilledButton.styleFrom(
              disabledBackgroundColor: p.onInkBand.withValues(alpha: 0.10),
              disabledForegroundColor: p.onInkBand.withValues(alpha: 0.6),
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
    final tone = _Tone.of(context, state.kind);
    final time = state.confirmedAt;
    final message = state.message ?? (time != null ? l.reachedHomeAt(Fmt.timeOfInstant(time)) : l.reachedHomeLabel);
    return _Band(
      key: const ValueKey('rh-confirmed'),
      tone: tone,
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
        JourneyTrack(state: state, surface: tone.mid),
      ],
    );
  }
}

/// Class started -> class ended -> home, as three stops on one line.
///
/// The line fills in through the evening: solid while it is behind the child,
/// dashed in the highlighter yellow while the family is waiting (coral once
/// overdue), mint once they are home, with the minutes it took marked on it.
class JourneyTrack extends StatelessWidget {
  const JourneyTrack({super.key, required this.state, this.surface});

  final ReachedHomeState state;

  /// What the band behind the track is filled with (stops not reached yet
  /// are hollow in it). Defaults to the ink band.
  final Color? surface;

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
    final waiting = state.kind == ReachedHomeKind.overdue ? _overdueAccent : p.highlighter;

    final timeStyle = context.text.titleMedium?.copyWith(
      fontFamily: Fonts.display,
      fontWeight: FontWeight.w700,
      fontSize: 17,
      color: p.onInkBand,
    );
    final labelStyle = context.text.labelSmall?.copyWith(color: p.onInkBand.withValues(alpha: 0.66));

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
                  faint: p.onInkBand.withValues(alpha: 0.2),
                  waiting: waiting,
                  home: _mint,
                  band: surface ?? p.inkBand,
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
        if (fill != null) canvas.drawCircle(o, _r + 4, Paint()..color = fill.withValues(alpha: 0.25));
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
      old.stage != stage ||
      old.reveal != reveal ||
      old.waiting != waiting ||
      old.line != line ||
      old.band != band ||
      old.home != home;
}

/// The check pops in once on a white disc, with a mint halo settling behind it.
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
                  color: _mint.withValues(alpha: 0.28 * halo),
                  shape: BoxShape.circle,
                ),
              ),
              Transform.scale(
                scale: 0.4 + 0.6 * pop,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(color: _mint, shape: BoxShape.circle),
                  child: Icon(Icons.check_rounded, color: p.onSafety, size: 26),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// No tap wanted today (holiday, missed, unknown): the reason on a softly
/// tinted card, and the Reached Home button shown disabled so parents always
/// know where it is.
class _QuietLine extends StatelessWidget {
  const _QuietLine({required this.state, required this.onHistory});

  final ReachedHomeState state;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final missed = state.kind == ReachedHomeKind.missed;
    // A holiday is calm (purple); a missed day asks for a little care (orange).
    final hue = missed ? p.orange : (state.kind == ReachedHomeKind.unknown ? p.blue : p.purple);
    final shape = BorderRadius.circular(Radii.hero);
    return Container(
      key: const ValueKey('rh-quiet'),
      decoration: BoxDecoration(
        borderRadius: shape,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(hue.withValues(alpha: p.isDark ? 0.22 : 0.14), p.surface),
            Color.alphaBlend(p.safetyDeep.withValues(alpha: p.isDark ? 0.14 : 0.08), p.surface),
          ],
        ),
        border: Border.all(color: hue.withValues(alpha: 0.3)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(
                icon: missed ? Icons.history_toggle_off_rounded : Icons.event_busy_rounded,
                hue: hue,
                size: 40,
                solid: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.rhStatusQuiet,
                      style: context.text.labelMedium?.copyWith(color: p.ink(hue), fontWeight: FontWeight.w700),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.message ?? l.reachedHomeNothingToday,
                      style: context.text.bodyMedium?.copyWith(color: p.textPrimary),
                    ),
                  ],
                ),
              ),
              _HistoryLink(onTap: onHistory, color: p.ink(hue)),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: null,
                style: FilledButton.styleFrom(
                  disabledBackgroundColor: hue.withValues(alpha: p.isDark ? 0.18 : 0.12),
                  disabledForegroundColor: p.ink(hue).withValues(alpha: 0.7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
                ),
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
    final c = color ?? context.palette.textSecondary;
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: c,
        overlayColor: c,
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
      'Voice note' => (StatusStyle.muted, Icons.mic_rounded, l.locVoiceNote),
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
