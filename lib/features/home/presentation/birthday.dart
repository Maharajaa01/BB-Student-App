import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/components/highlight.dart';
import '../../../design/components/press_scale.dart';
import '../../profile/presentation/profile_animations.dart' show BirthdayCakeAnimation;

/// "Asha", "Asha & Ravi", "Asha, Ravi & Mia": twins share one celebration.
String joinBirthdayNames(List<String> names) {
  if (names.length <= 1) return names.isEmpty ? '' : names.first;
  return '${names.sublist(0, names.length - 1).join(', ')} & ${names.last}';
}

/// Party poppers from both bottom corners and the birthday greeting on top.
/// Home opens it once per launch on a child's birthday; the banner replays it.
Future<void> showBirthdayCelebration(BuildContext context, {required String names}) {
  HapticFeedback.mediumImpact();
  final l = context.l10n;
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: l.happyBirthday,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: Motion.of(context, Motion.slow),
    pageBuilder: (context, _, _) => _Celebration(names: names),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: Motion.spring, reverseCurve: Curves.easeIn);
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: Tween(begin: 0.86, end: 1.0).animate(curved), child: child),
      );
    },
  );
}

class _Celebration extends StatelessWidget {
  const _Celebration({required this.names});

  final String names;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Taps go through the confetti to the barrier.
        if (Motion.enabled(context)) const IgnorePointer(child: ConfettiBurst()),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(Spacing.screen),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Material(
                color: p.surface,
                borderRadius: BorderRadius.circular(Radii.hero),
                clipBehavior: Clip.antiAlias,
                child: CustomPaint(
                  painter: _RuledPaperPainter(rule: p.hairline, margin: p.highlighter),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const BirthdayCakeAnimation(size: 120, isBirthdayToday: true),
                        const SizedBox(height: 12),
                        Semantics(
                          header: true,
                          child: Highlight(
                            child: Text(
                              l.birthdayGreetingTitle(names),
                              textAlign: TextAlign.center,
                              style: context.text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l.birthdayGreetingBody(names),
                          textAlign: TextAlign.center,
                          style: context.text.bodyMedium?.copyWith(color: p.textSecondary),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          autofocus: true,
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.celebration_rounded),
                          label: Text(l.birthdayThanks),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Home's birthday card: stays all day (IST) while it is the child's birthday.
class BirthdayBanner extends StatelessWidget {
  const BirthdayBanner({super.key, required this.names, required this.onTap});

  final String names;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final shape = BorderRadius.circular(Radii.lg);
    return Semantics(
      button: true,
      label: '${l.birthdayGreetingTitle(names)} ${l.birthdayBannerNote(names)}',
      child: PressScale(
        child: Material(
          color: Color.alphaBlend(p.highlighter.withValues(alpha: p.isDark ? 0.16 : 0.20), p.surface),
          borderRadius: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: p.highlighter, width: 5)),
              ),
              child: CustomPaint(
                painter: _SprinklesPainter(colors: _confettiColors(p)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        BirthdayCakeAnimation(size: 72, isBirthdayToday: true, onTap: onTap),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Highlight(
                                child: Text(
                                  l.birthdayGreetingTitle(names),
                                  style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(l.birthdayBannerNote(names), style: context.text.bodySmall),
                            ],
                          ),
                        ),
                        Icon(Icons.celebration_rounded, color: p.ink(p.orange)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

List<Color> _confettiColors(AppPalette p) =>
    [p.highlighter, p.blue, p.red, p.green, p.purple, p.orange, p.yellow];

/// Faint static confetti flecks on the banner's right side.
class _SprinklesPainter extends CustomPainter {
  const _SprinklesPainter({required this.colors});

  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    final paint = Paint();
    for (var i = 0; i < 14; i++) {
      final x = size.width * (0.45 + rnd.nextDouble() * 0.53);
      final y = size.height * rnd.nextDouble();
      paint.color = colors[i % colors.length].withValues(alpha: 0.35);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rnd.nextDouble() * math.pi);
      if (i.isEven) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(-3.5, -1.5, 7, 3), const Radius.circular(1)),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, 2, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SprinklesPainter old) => old.colors != colors;
}

/// The exercise book's ruled lines and a highlighter margin, behind the greeting.
class _RuledPaperPainter extends CustomPainter {
  const _RuledPaperPainter({required this.rule, required this.margin});

  final Color rule;
  final Color margin;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = rule.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (var y = 28.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    canvas.drawLine(
      const Offset(14, 0),
      Offset(14, size.height),
      Paint()
        ..color = margin.withValues(alpha: 0.8)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_RuledPaperPainter old) => old.rule != rule || old.margin != margin;
}

/// Two party poppers firing from the bottom corners, then the paper drifts down.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key, this.count = 140, this.duration = const Duration(milliseconds: 4200)});

  final int count;
  final Duration duration;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration)..forward();
  late final List<_Piece> _pieces = _spawn(widget.count);

  static List<_Piece> _spawn(int count) {
    final rnd = math.Random();
    return [
      for (var i = 0; i < count; i++)
        () {
          final left = i.isEven;
          // Aim up and in, from straight up to ~45° towards the middle.
          final angle = -math.pi / 2 + (left ? 1 : -1) * (0.08 + rnd.nextDouble() * 0.62);
          final speed = 1.5 + rnd.nextDouble() * 1.3; // screen heights per second
          return _Piece(
            left: left,
            vx: math.cos(angle) * speed,
            vy: math.sin(angle) * speed,
            delay: rnd.nextDouble() * 0.12 + (i % 4 == 0 ? 0.18 : 0),
            colorIndex: rnd.nextInt(7),
            shape: rnd.nextInt(3),
            size: 5 + rnd.nextDouble() * 6,
            spin: (rnd.nextDouble() - 0.5) * 14,
            flip: 4 + rnd.nextDouble() * 8,
            phase: rnd.nextDouble() * math.pi * 2,
          );
        }(),
    ];
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _confettiColors(context.palette);
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ConfettiPainter(
          pieces: _pieces,
          colors: colors,
          progress: _c,
          seconds: widget.duration.inMilliseconds / 1000,
        ),
      ),
    );
  }
}

class _Piece {
  const _Piece({
    required this.left,
    required this.vx,
    required this.vy,
    required this.delay,
    required this.colorIndex,
    required this.shape,
    required this.size,
    required this.spin,
    required this.flip,
    required this.phase,
  });

  final bool left;
  final double vx, vy, delay, size, spin, flip, phase;
  final int colorIndex, shape;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.pieces, required this.colors, required this.progress, required this.seconds})
      : super(repaint: progress);

  final List<_Piece> pieces;
  final List<Color> colors;
  final Animation<double> progress;
  final double seconds;

  static const _drag = 2.2; // per second
  static const _gravity = 0.9; // screen heights per second²

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final now = progress.value * seconds;
    final fadeFrom = seconds * 0.75;
    final paint = Paint();
    for (final piece in pieces) {
      final t = now - piece.delay;
      if (t <= 0) continue;
      // Linear drag with gravity: a fast pop that slows, then drifts down.
      final decay = (1 - math.exp(-_drag * t)) / _drag;
      const term = _gravity / _drag;
      final x0 = piece.left ? 0.0 : size.width;
      final x = x0 + piece.vx * h * decay + math.sin(t * 3 + piece.phase) * 12 * math.min(t, 1);
      final y = h + (term * t + (piece.vy - term) * decay) * h;
      if (y > h + 20 || x < -20 || x > size.width + 20) continue;

      final opacity = now < fadeFrom ? 1.0 : (1 - (now - fadeFrom) / (seconds - fadeFrom)).clamp(0.0, 1.0);
      paint.color = colors[piece.colorIndex % colors.length].withValues(alpha: opacity);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(piece.phase + piece.spin * t);
      // Paper turning over in the air.
      canvas.scale(1, math.cos(piece.phase + piece.flip * t).abs() * 0.8 + 0.2);
      final s = piece.size;
      switch (piece.shape) {
        case 0:
          canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: s, height: s * 0.6), paint);
        case 1:
          canvas.drawCircle(Offset.zero, s * 0.38, paint);
        default:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: s * 1.6, height: s * 0.35),
              Radius.circular(s * 0.2),
            ),
            paint,
          );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.pieces != pieces || old.colors != colors;
}
