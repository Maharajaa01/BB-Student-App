import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/context_ext.dart';

/// Animated golden orbital halo, twinkling sparkles, and tap-ripple around the
/// student's photo in the profile hero card.
class StudentPhotoHalo extends StatefulWidget {
  const StudentPhotoHalo({
    super.key,
    required this.child,
    required this.accent,
    required this.secondary,
    this.avatarSize = 78,
    this.frameSize = 104,
  });

  final Widget child;
  final Color accent;
  final Color secondary;
  final double avatarSize;
  final double frameSize;

  @override
  State<StudentPhotoHalo> createState() => _StudentPhotoHaloState();
}

class _StudentPhotoHaloState extends State<StudentPhotoHalo> with TickerProviderStateMixin {
  late final AnimationController _orbit = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.enabled(context)) {
      if (!_orbit.isAnimating) _orbit.repeat();
    } else {
      _orbit.stop();
    }
  }

  @override
  void dispose() {
    _orbit.dispose();
    _burst.dispose();
    super.dispose();
  }

  void _triggerBurst() {
    HapticFeedback.lightImpact();
    if (Motion.enabled(context)) {
      _burst.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _triggerBurst,
      behavior: HitTestBehavior.opaque,
      child: SizedBox.square(
        dimension: widget.frameSize,
        child: AnimatedBuilder(
          animation: Listenable.merge([_orbit, _burst]),
          builder: (context, child) {
            final pulse = _burst.isAnimating
                ? 1.0 + math.sin(_burst.value * math.pi) * 0.055
                : 1.0;
            return CustomPaint(
              painter: _PhotoHaloPainter(
                progress: _orbit.value,
                burst: _burst.isAnimating ? _burst.value : 0.0,
                accent: widget.accent,
                secondary: widget.secondary,
                avatarRadius: widget.avatarSize / 2 + 3,
              ),
              child: Center(
                child: Transform.scale(scale: pulse, child: child),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.24),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _PhotoHaloPainter extends CustomPainter {
  const _PhotoHaloPainter({
    required this.progress,
    required this.burst,
    required this.accent,
    required this.secondary,
    required this.avatarRadius,
  });

  final double progress;
  final double burst;
  final Color accent;
  final Color secondary;
  final double avatarRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final angle = progress * math.pi * 2;
    final breathe = 0.5 + 0.5 * math.sin(angle * 2);

    // Soft breathing radial glow behind the photo.
    final glowRadius = avatarRadius + 14 + breathe * 3;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accent.withValues(alpha: 0.34 + breathe * 0.12),
          secondary.withValues(alpha: 0.14),
          accent.withValues(alpha: 0.0),
        ],
        stops: const [0.45, 0.78, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: glowRadius));
    canvas.drawCircle(center, glowRadius, glowPaint);

    // Subtle thin dashed/faint outer guide track.
    final orbitRadius = avatarRadius + 7.5;
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = Colors.white.withValues(alpha: 0.16);
    canvas.drawCircle(center, orbitRadius, trackPaint);

    // Primary luminous golden orbital arc.
    final arcRect = Rect.fromCircle(center: center, radius: orbitRadius);
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.4
      ..shader = SweepGradient(
        transform: GradientRotation(angle),
        colors: [
          accent.withValues(alpha: 0.0),
          accent.withValues(alpha: 0.35),
          accent.withValues(alpha: 0.95),
          Colors.white.withValues(alpha: 0.95),
          accent.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.25, 0.65, 0.88, 1.0],
      ).createShader(arcRect);
    canvas.drawArc(arcRect, angle, math.pi * 1.15, false, arcPaint);

    // Counter-rotating secondary arc in child's accent hue.
    final innerOrbit = avatarRadius + 4.5;
    final innerRect = Rect.fromCircle(center: center, radius: innerOrbit);
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6
      ..color = secondary.withValues(alpha: 0.65);
    canvas.drawArc(innerRect, -angle + math.pi * 0.3, math.pi * 0.55, false, innerPaint);

    // Orbiting bright beacon dot on the primary arc head.
    final headAngle = angle + math.pi * 1.15;
    final headOffset = center + Offset(math.cos(headAngle), math.sin(headAngle)) * orbitRadius;
    canvas.drawCircle(headOffset, 4.2, Paint()..color = accent.withValues(alpha: 0.35));
    canvas.drawCircle(headOffset, 2.3, Paint()..color = Colors.white);

    // Twinkling 4-point sparkles near the photo perimeter (bobbing gently).
    final sparkles = [
      (baseAngle: -math.pi * 0.22, dist: orbitRadius + 4.5, maxSize: 5.5, phase: 0.0, color: accent),
      (baseAngle: math.pi * 0.78, dist: orbitRadius + 4.0, maxSize: 4.5, phase: 2.1, color: Colors.white),
      (baseAngle: -math.pi * 0.72, dist: orbitRadius + 3.5, maxSize: 3.8, phase: 4.2, color: accent),
    ];
    for (final sp in sparkles) {
      final wave = 0.5 + 0.5 * math.sin(angle * 2 + sp.phase);
      final drift = math.sin(angle + sp.phase) * 0.08;
      final a = sp.baseAngle + drift;
      final pos = center + Offset(math.cos(a), math.sin(a)) * (sp.dist + wave * 2.0);
      _drawFourPointStar(
        canvas,
        pos,
        sp.maxSize * (0.45 + 0.55 * wave),
        sp.color.withValues(alpha: 0.45 + 0.55 * wave),
      );
    }

    // Tap celebration ripple + radiating micro-sparkles.
    if (burst > 0) {
      final rippleR = avatarRadius + 6 + burst * 18;
      final fade = (1.0 - burst).clamp(0.0, 1.0);
      canvas.drawCircle(
        center,
        rippleR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0 * fade
          ..color = accent.withValues(alpha: 0.75 * fade),
      );
      for (var i = 0; i < 6; i++) {
        final a = i * (math.pi / 3) + 0.3;
        final pos = center + Offset(math.cos(a), math.sin(a)) * (avatarRadius + 8 + burst * 14);
        _drawFourPointStar(canvas, pos, 4.2 * fade, accent.withValues(alpha: fade));
      }
    }
  }

  @override
  bool shouldRepaint(_PhotoHaloPainter old) =>
      old.progress != progress ||
      old.burst != burst ||
      old.accent != accent ||
      old.secondary != secondary ||
      old.avatarRadius != avatarRadius;
}

/// Custom-drawn animated Birthday Cake with flickering candle flames,
/// gentle floating sparkles/confetti, and a joyful bounce on tap.
class BirthdayCakeAnimation extends StatefulWidget {
  const BirthdayCakeAnimation({
    super.key,
    this.size = 86,
    this.isBirthdayToday = false,
    this.onTap,
  });

  final double size;
  final bool isBirthdayToday;
  final VoidCallback? onTap;

  @override
  State<BirthdayCakeAnimation> createState() => _BirthdayCakeAnimationState();
}

class _BirthdayCakeAnimationState extends State<BirthdayCakeAnimation> with TickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );
  late final AnimationController _celebrate = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.enabled(context)) {
      if (!_loop.isAnimating) _loop.repeat();
    } else {
      _loop.stop();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    _celebrate.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    if (Motion.enabled(context)) {
      _celebrate.forward(from: 0);
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: Listenable.merge([_loop, _celebrate]),
            builder: (context, _) {
              final bounce = _celebrate.isAnimating
                  ? 1.0 + math.sin(_celebrate.value * math.pi * 2) * (1.0 - _celebrate.value) * 0.1
                  : 1.0;
              return Transform.scale(
                scale: bounce,
                child: CustomPaint(
                  painter: _BirthdayCakePainter(
                    progress: _loop.value,
                    celebrate: _celebrate.isAnimating ? _celebrate.value : 0.0,
                    isBirthdayToday: widget.isBirthdayToday,
                    gold: p.highlighter,
                    purple: p.purple,
                    blue: p.blue,
                    green: p.green,
                    orange: p.orange,
                    red: p.red,
                    plateColor: p.isDark ? const Color(0xFF2B2B33) : const Color(0xFFE9E9EE),
                    plateHighlight: p.isDark ? const Color(0xFF3E3E48) : Colors.white,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BirthdayCakePainter extends CustomPainter {
  const _BirthdayCakePainter({
    required this.progress,
    required this.celebrate,
    required this.isBirthdayToday,
    required this.gold,
    required this.purple,
    required this.blue,
    required this.green,
    required this.orange,
    required this.red,
    required this.plateColor,
    required this.plateHighlight,
  });

  final double progress;
  final double celebrate;
  final bool isBirthdayToday;
  final Color gold;
  final Color purple;
  final Color blue;
  final Color green;
  final Color orange;
  final Color red;
  final Color plateColor;
  final Color plateHighlight;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = progress * math.pi * 2;
    final bob = math.sin(t) * (h * 0.014);

    // Warm candlelight glow behind the top of the cake.
    final glowCenter = Offset(w * 0.5, h * 0.28 + bob);
    final glowAlpha = (isBirthdayToday ? 0.36 : 0.24) + 0.08 * math.sin(t * 2);
    canvas.drawCircle(
      glowCenter,
      w * 0.38,
      Paint()
        ..shader = RadialGradient(
          colors: [gold.withValues(alpha: glowAlpha), gold.withValues(alpha: 0.0)],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: w * 0.38)),
    );

    // Cake plate / stand at the bottom.
    final plateY = h * 0.855;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, plateY + h * 0.03), width: w * 0.72, height: h * 0.09),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );
    final plateRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.5, plateY), width: w * 0.76, height: h * 0.08),
      Radius.circular(h * 0.04),
    );
    canvas.drawRRect(plateRect, Paint()..color = plateColor);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.5, plateY - h * 0.012), width: w * 0.68, height: h * 0.025),
        Radius.circular(h * 0.015),
      ),
      Paint()..color = plateHighlight.withValues(alpha: 0.7),
    );

    canvas.save();
    canvas.translate(0, bob);

    // Bottom tier (warm sponge + golden band).
    final botRect = Rect.fromLTWH(w * 0.19, h * 0.58, w * 0.62, h * 0.245);
    final botRRect = RRect.fromRectAndCorners(
      botRect,
      topLeft: Radius.circular(w * 0.06),
      topRight: Radius.circular(w * 0.06),
      bottomLeft: Radius.circular(w * 0.04),
      bottomRight: Radius.circular(w * 0.04),
    );
    canvas.drawRRect(
      botRRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFD86B), Color(0xFFFFB902)],
        ).createShader(botRect),
    );

    // Subtle filling stripe across bottom tier.
    canvas.drawRect(
      Rect.fromLTWH(botRect.left, botRect.top + botRect.height * 0.54, botRect.width, h * 0.032),
      Paint()..color = Colors.white.withValues(alpha: 0.62),
    );

    // Cream frosting drips over bottom tier.
    _drawFrostingDrips(canvas, botRect, const Color(0xFFFFF8EC), drips: 5, dropScale: h * 0.045);

    // Top tier (berry-plum gradient with cream icing).
    final topRect = Rect.fromLTWH(w * 0.27, h * 0.39, w * 0.46, h * 0.195);
    final topRRect = RRect.fromRectAndCorners(
      topRect,
      topLeft: Radius.circular(w * 0.06),
      topRight: Radius.circular(w * 0.06),
      bottomLeft: Radius.circular(w * 0.03),
      bottomRight: Radius.circular(w * 0.03),
    );
    canvas.drawRRect(
      topRRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(purple, Colors.white, 0.25)!, purple],
        ).createShader(topRect),
    );

    // Pinkish-cream icing drips over top tier.
    _drawFrostingDrips(canvas, topRect, const Color(0xFFFFEEF6), drips: 4, dropScale: h * 0.042);

    // Colorful sprinkles on the frosting.
    final sprinkleData = [
      (x: 0.34, y: 0.425, c: gold),
      (x: 0.46, y: 0.418, c: blue),
      (x: 0.58, y: 0.428, c: green),
      (x: 0.66, y: 0.42, c: orange),
      (x: 0.26, y: 0.615, c: red),
      (x: 0.40, y: 0.61, c: purple),
      (x: 0.54, y: 0.62, c: blue),
      (x: 0.70, y: 0.612, c: green),
    ];
    for (final sp in sprinkleData) {
      canvas.drawCircle(Offset(w * sp.x, h * sp.y), w * 0.017, Paint()..color = sp.c);
    }

    // Three candles with animated flickering flames.
    final candles = [
      (x: 0.38, h: 0.145, color: blue, phase: 0.0),
      (x: 0.50, h: 0.17, color: red, phase: 1.7),
      (x: 0.62, h: 0.145, color: green, phase: 3.1),
    ];
    for (final c in candles) {
      final cx = w * c.x;
      final base = h * 0.395;
      final ch = h * c.h;
      final cw = w * 0.052;
      final candleRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - cw / 2, base - ch, cw, ch),
        Radius.circular(cw * 0.4),
      );
      canvas.drawRRect(candleRect, Paint()..color = c.color);
      // Diagonal white stripe highlight on candle.
      canvas.drawLine(
        Offset(cx - cw * 0.25, base - ch * 0.65),
        Offset(cx + cw * 0.25, base - ch * 0.42),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.65)
          ..strokeWidth = w * 0.014
          ..strokeCap = StrokeCap.round,
      );

      // Wick.
      final wickTop = Offset(cx, base - ch - h * 0.025);
      canvas.drawLine(
        Offset(cx, base - ch),
        wickTop,
        Paint()
          ..color = const Color(0xFF3F3F46)
          ..strokeWidth = w * 0.013
          ..strokeCap = StrokeCap.round,
      );

      // Flickering flame.
      final sway = math.sin(t * 2 + c.phase) * (w * 0.016) + math.cos(t * 3 + c.phase) * (w * 0.008);
      final scaleY = 1.0 + math.sin(t * 3 + c.phase) * 0.14;
      final flameH = h * 0.095 * scaleY;
      final flameW = w * 0.056;
      final tip = Offset(wickTop.dx + sway, wickTop.dy - flameH);

      // Flame halo.
      canvas.drawCircle(
        Offset(wickTop.dx + sway * 0.5, wickTop.dy - flameH * 0.45),
        flameW * 1.45,
        Paint()..color = gold.withValues(alpha: 0.34),
      );

      // Outer flame teardrop.
      final outerPath = Path()
        ..moveTo(wickTop.dx, wickTop.dy)
        ..cubicTo(
          wickTop.dx - flameW * 0.85,
          wickTop.dy - flameH * 0.28,
          tip.dx - flameW * 0.45,
          tip.dy + flameH * 0.32,
          tip.dx,
          tip.dy,
        )
        ..cubicTo(
          tip.dx + flameW * 0.45,
          tip.dy + flameH * 0.32,
          wickTop.dx + flameW * 0.85,
          wickTop.dy - flameH * 0.28,
          wickTop.dx,
          wickTop.dy,
        );
      canvas.drawPath(
        outerPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [orange, gold],
          ).createShader(Rect.fromPoints(Offset(wickTop.dx - flameW, tip.dy), Offset(wickTop.dx + flameW, wickTop.dy))),
      );

      // Inner bright core.
      final innerTip = Offset(wickTop.dx + sway * 0.6, wickTop.dy - flameH * 0.55);
      final innerPath = Path()
        ..moveTo(wickTop.dx, wickTop.dy - h * 0.006)
        ..quadraticBezierTo(wickTop.dx - flameW * 0.38, wickTop.dy - flameH * 0.25, innerTip.dx, innerTip.dy)
        ..quadraticBezierTo(wickTop.dx + flameW * 0.38, wickTop.dy - flameH * 0.25, wickTop.dx, wickTop.dy - h * 0.006);
      canvas.drawPath(innerPath, Paint()..color = const Color(0xFFFFFAD6));
    }

    canvas.restore();

    // Floating rising sparkles & confetti around the cake.
    final floatParticles = [
      (x: 0.16, baseY: 0.44, rise: 0.22, phase: 0.0, size: 4.5, star: true, color: gold),
      (x: 0.84, baseY: 0.42, rise: 0.24, phase: 1.4, size: 4.2, star: true, color: gold),
      (x: 0.22, baseY: 0.25, rise: 0.16, phase: 2.7, size: 2.4, star: false, color: purple),
      (x: 0.78, baseY: 0.24, rise: 0.18, phase: 3.9, size: 2.4, star: false, color: blue),
      (x: 0.50, baseY: 0.14, rise: 0.10, phase: 0.8, size: 3.6, star: true, color: gold),
      if (isBirthdayToday) ...[
        (x: 0.12, baseY: 0.62, rise: 0.26, phase: 2.1, size: 2.6, star: false, color: red),
        (x: 0.88, baseY: 0.60, rise: 0.26, phase: 4.5, size: 2.6, star: false, color: green),
      ],
    ];
    for (final pt in floatParticles) {
      final cycle = (progress + pt.phase / (math.pi * 2)) % 1.0;
      final fade = math.sin(cycle * math.pi).clamp(0.0, 1.0);
      final px = w * pt.x + math.sin(cycle * math.pi * 2 + pt.phase) * (w * 0.025);
      final py = h * (pt.baseY - cycle * pt.rise);
      final col = pt.color.withValues(alpha: fade * 0.92);
      if (pt.star) {
        _drawFourPointStar(canvas, Offset(px, py), pt.size * (0.65 + 0.35 * fade), col);
      } else {
        canvas.drawCircle(Offset(px, py), pt.size, Paint()..color = col);
      }
    }

    // Extra celebratory confetti burst on tap.
    if (celebrate > 0) {
      final fade = (1.0 - celebrate).clamp(0.0, 1.0);
      final colors = [gold, red, blue, green, purple, orange];
      for (var i = 0; i < 10; i++) {
        final angle = -math.pi * 0.88 + (i / 9) * math.pi * 0.76;
        final dist = w * (0.14 + celebrate * 0.36);
        final origin = Offset(w * 0.5, h * 0.34);
        final pos = origin + Offset(math.cos(angle) * dist, math.sin(angle) * dist + celebrate * celebrate * h * 0.12);
        final col = colors[i % colors.length].withValues(alpha: fade);
        if (i.isEven) {
          _drawFourPointStar(canvas, pos, 4.0 * fade, col);
        } else {
          canvas.drawCircle(pos, 2.6 * fade, Paint()..color = col);
        }
      }
    }
  }

  void _drawFrostingDrips(Canvas canvas, Rect rect, Color color, {required int drips, required double dropScale}) {
    final path = Path()
      ..moveTo(rect.left, rect.top + dropScale * 0.8)
      ..lineTo(rect.left, rect.top + rect.width * 0.06)
      ..quadraticBezierTo(rect.left, rect.top, rect.left + rect.width * 0.06, rect.top)
      ..lineTo(rect.right - rect.width * 0.06, rect.top)
      ..quadraticBezierTo(rect.right, rect.top, rect.right, rect.top + rect.width * 0.06)
      ..lineTo(rect.right, rect.top + dropScale * 0.8);

    final seg = rect.width / drips;
    for (var i = drips - 1; i >= 0; i--) {
      final xEnd = rect.left + i * seg;
      final xMid = xEnd + seg * 0.5;
      final extra = (i.isEven ? 1.0 : 0.6) * dropScale;
      path.quadraticBezierTo(xMid, rect.top + dropScale + extra, xEnd, rect.top + dropScale * 0.75);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BirthdayCakePainter old) =>
      old.progress != progress ||
      old.celebrate != celebrate ||
      old.isBirthdayToday != isBirthdayToday ||
      old.gold != gold ||
      old.plateColor != plateColor;
}

void _drawFourPointStar(Canvas canvas, Offset center, double radius, Color color) {
  if (radius <= 0.2) return;
  final inner = radius * 0.32;
  final path = Path()
    ..moveTo(center.dx, center.dy - radius)
    ..quadraticBezierTo(center.dx + inner * 0.4, center.dy - inner * 0.4, center.dx + radius, center.dy)
    ..quadraticBezierTo(center.dx + inner * 0.4, center.dy + inner * 0.4, center.dx, center.dy + radius)
    ..quadraticBezierTo(center.dx - inner * 0.4, center.dy + inner * 0.4, center.dx - radius, center.dy)
    ..quadraticBezierTo(center.dx - inner * 0.4, center.dy - inner * 0.4, center.dx, center.dy - radius)
    ..close();
  canvas.drawPath(path, Paint()..color = color);
}
