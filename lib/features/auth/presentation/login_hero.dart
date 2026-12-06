import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/components/press_scale.dart';
import '../../splash/presentation/splash_screen.dart';

/// The three interactive showcase scenes in the login hero.
enum LoginHeroScene { family, study, safety }

class _FloatingIconSpec {
  const _FloatingIconSpec({
    required this.icon,
    required this.scene,
    required this.alignment,
    required this.phase,
    required this.depth,
    required this.hueSelector,
  });

  final IconData icon;
  final LoginHeroScene scene;
  final Alignment alignment;
  final double phase;
  final double depth;
  final Color Function(AppPalette p) hueSelector;
}

/// Interactive ink-navy hero for the login screen.
///
/// Combines the BB Academy brand mark, three swipeable/tappable editorial
/// illustrations, orbiting floating icons that respond to touch, and pointer
/// drag parallax. Collapses smoothly to [_CompactHeader] when the keyboard
/// opens so the sign-in form remains accessible on small phones.
class LoginHero extends StatelessWidget {
  const LoginHero({super.key, required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final top = MediaQuery.paddingOf(context).top;
    final duration = Motion.of(context, Motion.normal);

    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(compact ? Radii.lg : Radii.hero)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: p.isDark
                ? const [Color(0xFF0B1126), Color(0xFF16234A), Color(0xFF1E3269)]
                : const [Color(0xFF0E1734), Color(0xFF16213E), Color(0xFF1F3886)],
          ),
        ),
        child: OnInkBand(
          child: SizedBox(
            width: double.infinity,
            child: AnimatedSize(
              duration: duration,
              curve: Motion.standard,
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  Spacing.md,
                  top + (compact ? Spacing.sm : Spacing.md),
                  Spacing.md,
                  compact ? Spacing.md : Spacing.lg,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: Spacing.maxContentWidth),
                    child: AnimatedSwitcher(
                      duration: duration,
                      layoutBuilder: (current, previous) =>
                          Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
                      child: compact
                          ? const _CompactHeader(key: ValueKey('compact'))
                          : const _InteractiveFullHero(key: ValueKey('full')),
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

class _CompactHeader extends StatelessWidget {
  const _CompactHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: 'BB Academy',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AcademyLogo(size: 36, glow: false),
          const SizedBox(width: 10),
          Text(
            'BB Academy',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: Fonts.display,
              fontWeight: FontWeight.w700,
              fontSize: 20,
              letterSpacing: -0.3,
              color: p.onInkBand,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: p.highlighter, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }
}

class _InteractiveFullHero extends StatefulWidget {
  const _InteractiveFullHero({super.key});

  @override
  State<_InteractiveFullHero> createState() => _InteractiveFullHeroState();
}

class _InteractiveFullHeroState extends State<_InteractiveFullHero> with TickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  LoginHeroScene _scene = LoginHeroScene.family;
  Offset _dragOffset = Offset.zero;
  int _tappedIconIndex = -1;

  static final List<_FloatingIconSpec> _floatingIcons = [
    _FloatingIconSpec(
      icon: Icons.school_rounded,
      scene: LoginHeroScene.family,
      alignment: const Alignment(-0.88, -0.88),
      phase: 0.0,
      depth: 1.2,
      hueSelector: (p) => p.highlighter,
    ),
    _FloatingIconSpec(
      icon: Icons.event_available_rounded,
      scene: LoginHeroScene.family,
      alignment: const Alignment(0.88, 0.88),
      phase: 1.1,
      depth: 0.95,
      hueSelector: (p) => p.blue,
    ),
    _FloatingIconSpec(
      icon: Icons.menu_book_rounded,
      scene: LoginHeroScene.study,
      alignment: const Alignment(-0.98, 0.0),
      phase: 2.2,
      depth: 1.1,
      hueSelector: (p) => p.purple,
    ),
    _FloatingIconSpec(
      icon: Icons.emoji_events_rounded,
      scene: LoginHeroScene.study,
      alignment: const Alignment(0.88, -0.88),
      phase: 3.3,
      depth: 1.25,
      hueSelector: (p) => p.orange,
    ),
    _FloatingIconSpec(
      icon: Icons.home_rounded,
      scene: LoginHeroScene.safety,
      alignment: const Alignment(0.98, 0.0),
      phase: 4.4,
      depth: 1.05,
      hueSelector: (p) => p.safety,
    ),
    _FloatingIconSpec(
      icon: Icons.verified_user_rounded,
      scene: LoginHeroScene.safety,
      alignment: const Alignment(-0.88, 0.88),
      phase: 5.5,
      depth: 0.9,
      hueSelector: (p) => p.green,
    ),
  ];

  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      for (final s in LoginHeroScene.values) {
        precacheImage(AssetImage(_assetFor(s)), context);
      }
    }
    if (Motion.enabled(context)) {
      if (!_float.isAnimating) _float.repeat();
    } else {
      _float.stop();
    }
  }

  @override
  void dispose() {
    _float.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _selectScene(LoginHeroScene next, {int iconIndex = -1}) {
    HapticFeedback.selectionClick();
    setState(() {
      _scene = next;
      _tappedIconIndex = iconIndex;
    });
    if (Motion.enabled(context)) _pulse.forward(from: 0);
  }

  void _cycleScene(int delta) {
    const values = LoginHeroScene.values;
    final next = values[(_scene.index + delta + values.length) % values.length];
    _selectScene(next);
  }

  String _assetFor(LoginHeroScene scene) => switch (scene) {
        LoginHeroScene.family => 'assets/images/login_hero.jpg',
        LoginHeroScene.study => 'assets/images/login_academics.jpg',
        LoginHeroScene.safety => 'assets/images/login_safety.jpg',
      };

  Color _accentFor(LoginHeroScene scene, AppPalette p) => switch (scene) {
        LoginHeroScene.family => p.highlighter,
        LoginHeroScene.study => p.purple,
        LoginHeroScene.safety => p.safety,
      };

  (String title, String body) _copyFor(LoginHeroScene scene, BuildContext context) {
    final l = context.l10n;
    return switch (scene) {
      LoginHeroScene.family => (l.loginSceneFamilyTitle, l.loginTagline),
      LoginHeroScene.study => (l.loginSceneStudyTitle, l.loginSceneStudyBody),
      LoginHeroScene.safety => (l.loginSceneSafetyTitle, l.loginSceneSafetyBody),
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final accent = _accentFor(_scene, p);
    final (title, body) = _copyFor(_scene, context);
    final motionOn = Motion.enabled(context);
    final fast = Motion.of(context, Motion.fast);
    final normal = Motion.of(context, Motion.normal);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Brand badge row: logo + wordmark + scene dots.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PressScale(
              scale: 0.92,
              child: GestureDetector(
                onTap: () => _cycleScene(1),
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, child) {
                    final s = _tappedIconIndex == -1 && _pulse.isAnimating
                        ? 1.0 + math.sin(_pulse.value * math.pi) * 0.08
                        : 1.0;
                    return Transform.scale(scale: s, child: child);
                  },
                  child: const AcademyLogo(size: 46, glow: true),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'BB Academy',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontFamily: Fonts.display,
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      letterSpacing: -0.3,
                      color: p.onInkBand,
                    ),
                  ),
                  const SizedBox(height: 3),
                  AnimatedContainer(
                    duration: normal,
                    curve: Motion.standard,
                    width: 44,
                    height: 3,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.sm),

        // Dedicated visual stage (no Text widgets inside, so floating icons
        // never intersect or clip any text on narrow phones).
        ExcludeSemantics(
          child: SizedBox(
            height: 176,
            width: double.infinity,
            child: ClipRect(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (details) {
                  if (!motionOn) return;
                  setState(() {
                    _dragOffset = Offset(
                      (_dragOffset.dx + details.delta.dx * 0.35).clamp(-18.0, 18.0),
                      0,
                    );
                  });
                },
                onHorizontalDragEnd: (details) {
                  final vx = details.primaryVelocity ?? 0;
                  if (vx < -220) {
                    _cycleScene(1);
                  } else if (vx > 220) {
                    _cycleScene(-1);
                  }
                  setState(() => _dragOffset = Offset.zero);
                },
                onHorizontalDragCancel: () => setState(() => _dragOffset = Offset.zero),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final imgWidth = math.min(208.0, constraints.maxWidth * 0.54);
                    final imgHeight = imgWidth * 0.75; // 4:3 matches generated art.
                    return AnimatedBuilder(
                      animation: Listenable.merge([_float, _pulse]),
                      builder: (context, _) {
                        final t = motionOn ? _float.value * math.pi * 2 : 0.0;
                        final bobY = motionOn ? math.sin(t) * 4.0 : 0.0;
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            // Concentric pulsing rings behind the illustration.
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _HeroRingsPainter(
                                  ink: p.onInkBand,
                                  accent: accent,
                                  phase: t,
                                  parallaxX: _dragOffset.dx * 0.4,
                                ),
                              ),
                            ),

                            // Central interactive illustration card with edge blend.
                            Transform.translate(
                              offset: Offset(_dragOffset.dx, bobY),
                              child: GestureDetector(
                                onTap: () => _cycleScene(1),
                                child: AnimatedContainer(
                                  duration: normal,
                                  curve: Motion.standard,
                                  width: imgWidth,
                                  height: imgHeight,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF16213E),
                                    borderRadius: BorderRadius.circular(Radii.lg),
                                    border: Border.all(
                                      color: accent.withValues(alpha: 0.45),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: accent.withValues(alpha: 0.22),
                                        blurRadius: 22,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(Radii.lg - 1.5),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        AnimatedSwitcher(
                                          duration: Motion.of(context, Motion.slow),
                                          switchInCurve: Motion.standard,
                                          switchOutCurve: Motion.standard,
                                          transitionBuilder: (child, anim) => FadeTransition(
                                            opacity: anim,
                                            child: ScaleTransition(
                                              scale: Tween(begin: 0.94, end: 1.0).animate(anim),
                                              child: child,
                                            ),
                                          ),
                                          child: Image.asset(
                                            _assetFor(_scene),
                                            key: ValueKey(_scene),
                                            fit: BoxFit.cover,
                                            cacheWidth: 720,
                                            gaplessPlayback: true,
                                            filterQuality: FilterQuality.medium,
                                          ),
                                        ),
                                        // Subtle edge vignette so the illustration melts into the navy stage.
                                        DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: RadialGradient(
                                              radius: 0.94,
                                              colors: [
                                                Colors.transparent,
                                                const Color(0xFF16213E).withValues(alpha: 0.28),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // 6 floating interactive icon badges orbiting the showcase.
                            for (var i = 0; i < _floatingIcons.length; i++)
                              _FloatingIconChip(
                                spec: _floatingIcons[i],
                                active: _floatingIcons[i].scene == _scene,
                                justTapped: _tappedIconIndex == i ? _pulse.value : 0,
                                phase: t,
                                dragOffset: _dragOffset,
                                stageSize: Size(constraints.maxWidth, 176),
                                duration: fast,
                                onTap: () => _selectScene(_floatingIcons[i].scene, iconIndex: i),
                              ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Spacing.sm),

        // Interactive scene indicator pills.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final s in LoginHeroScene.values) ...[
              if (s.index > 0) const SizedBox(width: 6),
              _SceneDot(
                active: s == _scene,
                accent: _accentFor(s, p),
                onTap: () => _selectScene(s),
              ),
            ],
          ],
        ),
        const SizedBox(height: Spacing.sm),

        // Dynamic localized spotlight headline + tagline for the selected scene.
        AnimatedSwitcher(
          duration: normal,
          switchInCurve: Motion.standard,
          switchOutCurve: Motion.standard,
          layoutBuilder: (current, previous) =>
              Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
          child: ConstrainedBox(
            key: ValueKey(_scene),
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: Fonts.display,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    height: 1.2,
                    color: p.onInkBand,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: Fonts.body,
                    fontSize: 13.5,
                    height: 1.4,
                    color: p.onInkBand.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l.loginTapToExplore,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: Fonts.body,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: accent.withValues(alpha: 0.88),
          ),
        ),
      ],
    );
  }
}

class _FloatingIconChip extends StatelessWidget {
  const _FloatingIconChip({
    required this.spec,
    required this.active,
    required this.justTapped,
    required this.phase,
    required this.dragOffset,
    required this.stageSize,
    required this.duration,
    required this.onTap,
  });

  final _FloatingIconSpec spec;
  final bool active;
  final double justTapped;
  final double phase;
  final Offset dragOffset;
  final Size stageSize;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hue = spec.hueSelector(p);
    final angle = phase + spec.phase;
    final floatDx = math.cos(angle * 0.9) * 3.0;
    final floatDy = math.sin(angle) * 4.5;
    final tilt = math.sin(angle * 0.7) * 0.06;

    // Anchor inside the stage with safe edge margin so chips stay well separated.
    final usableW = math.max(0.0, stageSize.width - 48);
    final usableH = math.max(0.0, stageSize.height - 46);
    final baseDx = spec.alignment.x * (usableW / 2);
    final baseDy = spec.alignment.y * (usableH / 2);

    final pop = justTapped > 0 ? math.sin(justTapped * math.pi) * 0.16 : 0.0;
    final scale = (active ? 1.12 : 0.94) + pop;

    return Transform.translate(
      offset: Offset(
        baseDx + floatDx + dragOffset.dx * spec.depth,
        baseDy + floatDy,
      ),
      child: Transform.rotate(
        angle: tilt,
        child: PressScale(
          scale: 0.88,
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedScale(
              scale: scale,
              duration: duration,
              curve: Motion.spring,
              child: AnimatedContainer(
                duration: duration,
                curve: Motion.standard,
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: active
                      ? hue.withValues(alpha: 0.28)
                      : const Color(0xFF101935).withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: active ? hue : Colors.white.withValues(alpha: 0.18),
                    width: active ? 1.5 : 1.0,
                  ),
                  boxShadow: [
                    if (active)
                      BoxShadow(
                        color: hue.withValues(alpha: 0.36),
                        blurRadius: 14,
                        spreadRadius: 1,
                      )
                    else
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                  ],
                ),
                child: Icon(
                  spec.icon,
                  size: 20,
                  color: active ? hue : Colors.white.withValues(alpha: 0.86),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SceneDot extends StatelessWidget {
  const _SceneDot({required this.active, required this.accent, required this.onTap});

  final bool active;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = Motion.of(context, Motion.normal);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: AnimatedContainer(
          duration: duration,
          curve: Motion.standard,
          width: active ? 24 : 8,
          height: 6,
          decoration: BoxDecoration(
            color: active ? accent : Colors.white.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(Radii.pill),
          ),
        ),
      ),
    );
  }
}

class _HeroRingsPainter extends CustomPainter {
  const _HeroRingsPainter({
    required this.ink,
    required this.accent,
    required this.phase,
    required this.parallaxX,
  });

  final Color ink;
  final Color accent;
  final double phase;
  final double parallaxX;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2 + parallaxX, size.height / 2);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final (radius, alpha) in [(76.0, 0.14), (104.0, 0.09), (132.0, 0.05)]) {
      final pulse = radius + math.sin(phase + radius * 0.04) * 2.5;
      ringPaint.color = ink.withValues(alpha: alpha);
      canvas.drawCircle(center, pulse, ringPaint);
    }

    // Orbiting highlight sparkles on the outer ring.
    final dotPaint = Paint()..color = accent.withValues(alpha: 0.65);
    for (var i = 0; i < 3; i++) {
      final a = phase * 0.5 + i * (math.pi * 2 / 3);
      final pos = center + Offset(math.cos(a) * 104, math.sin(a) * 72);
      canvas.drawCircle(pos, 2.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_HeroRingsPainter old) =>
      old.ink != ink || old.accent != accent || old.phase != phase || old.parallaxX != parallaxX;
}
