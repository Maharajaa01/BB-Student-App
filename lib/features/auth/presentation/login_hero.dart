import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/components/press_scale.dart';
import '../../splash/presentation/splash_screen.dart';

/// Company brand palette for the login experience (#FFB902, Black, White).
abstract final class LoginBrand {
  static const gold = Color(0xFFFFB902);
  static const goldBright = Color(0xFFFFCF40);
  static const black = Color(0xFF0B0B0B);
  static const charcoal = Color(0xFF161618);
  static const surfaceDark = Color(0xFF141416);
  static const surfaceRaisedDark = Color(0xFF1E1E22);
  static const white = Color(0xFFFFFFFF);
  static const offWhite = Color(0xFFF6F6F7);
  static const borderLight = Color(0xFFE4E4E7);
  static const borderDark = Color(0xFF2B2B30);
  static const textMutedLight = Color(0xFF52525B);
  static const textMutedDark = Color(0xFFA1A1AA);
}

/// The three interactive showcase scenes in the login hero.
enum LoginHeroScene { family, study, safety }

class _FloatingIconSpec {
  const _FloatingIconSpec({
    required this.icon,
    required this.scene,
    required this.alignment,
    required this.phase,
    required this.depth,
  });

  final IconData icon;
  final LoginHeroScene scene;
  final Alignment alignment;
  final double phase;
  final double depth;
}

/// Interactive Black, Gold (#FFB902), and White hero for the login screen.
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
    final top = MediaQuery.paddingOf(context).top;
    final duration = Motion.of(context, Motion.normal);

    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(compact ? Radii.lg : Radii.hero)),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF050505), LoginBrand.black, Color(0xFF1B1505)],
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
                  top + (compact ? Spacing.xs : Spacing.sm),
                  Spacing.md,
                  compact ? Spacing.sm : Spacing.md,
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
    return Semantics(
      label: 'BB Academy',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AcademyLogo(size: 36, glow: false),
          const SizedBox(width: 10),
          const Text(
            'BB Academy',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: Fonts.display,
              fontWeight: FontWeight.w700,
              fontSize: 20,
              letterSpacing: -0.3,
              color: LoginBrand.white,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: LoginBrand.gold, shape: BoxShape.circle),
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
  bool _precached = false;
  bool _dragging = false;

  /// Advances the showcase on its own; restarted after every user interaction
  /// so a manual pick always gets a full interval on screen.
  Timer? _autoTimer;
  static const _autoInterval = Duration(milliseconds: 1400);

  static const List<_FloatingIconSpec> _floatingIcons = [
    _FloatingIconSpec(
      icon: Icons.school_rounded,
      scene: LoginHeroScene.family,
      alignment: Alignment(-0.88, -0.88),
      phase: 0.0,
      depth: 1.2,
    ),
    _FloatingIconSpec(
      icon: Icons.event_available_rounded,
      scene: LoginHeroScene.family,
      alignment: Alignment(0.88, 0.88),
      phase: 1.1,
      depth: 0.95,
    ),
    _FloatingIconSpec(
      icon: Icons.menu_book_rounded,
      scene: LoginHeroScene.study,
      alignment: Alignment(-0.98, 0.0),
      phase: 2.2,
      depth: 1.1,
    ),
    _FloatingIconSpec(
      icon: Icons.emoji_events_rounded,
      scene: LoginHeroScene.study,
      alignment: Alignment(0.88, -0.88),
      phase: 3.3,
      depth: 1.25,
    ),
    _FloatingIconSpec(
      icon: Icons.home_rounded,
      scene: LoginHeroScene.safety,
      alignment: Alignment(0.98, 0.0),
      phase: 4.4,
      depth: 1.05,
    ),
    _FloatingIconSpec(
      icon: Icons.verified_user_rounded,
      scene: LoginHeroScene.safety,
      alignment: Alignment(-0.88, 0.88),
      phase: 5.5,
      depth: 0.9,
    ),
  ];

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
      if (_autoTimer == null) _restartAutoPlay();
    } else {
      _float.stop();
      _autoTimer?.cancel();
      _autoTimer = null;
    }
  }

  void _restartAutoPlay() {
    _autoTimer?.cancel();
    _autoTimer = Timer.periodic(_autoInterval, (_) {
      if (!mounted || _dragging) return;
      const values = LoginHeroScene.values;
      setState(() {
        _scene = values[(_scene.index + 1) % values.length];
        _tappedIconIndex = -1;
      });
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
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
    if (Motion.enabled(context)) {
      _pulse.forward(from: 0);
      _restartAutoPlay();
    }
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
    final (title, body) = _copyFor(_scene, context);
    final motionOn = Motion.enabled(context);
    final fast = Motion.of(context, Motion.fast);
    final normal = Motion.of(context, Motion.normal);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Compact brand badge row: logo + wordmark + gold bar.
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
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: LoginBrand.gold.withValues(alpha: 0.34),
                          blurRadius: 14,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: const AcademyLogo(size: 36, glow: false),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'BB Academy',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontFamily: Fonts.display,
                      fontWeight: FontWeight.w700,
                      fontSize: 19,
                      letterSpacing: -0.3,
                      color: LoginBrand.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  AnimatedContainer(
                    duration: normal,
                    curve: Motion.standard,
                    width: 40 + _scene.index * 6.0,
                    height: 3,
                    decoration: BoxDecoration(
                      color: LoginBrand.gold,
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
            height: 148,
            width: double.infinity,
            child: ClipRect(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: (_) => _dragging = true,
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
                  _dragging = false;
                  final vx = details.primaryVelocity ?? 0;
                  if (vx < -220) {
                    _cycleScene(1);
                  } else if (vx > 220) {
                    _cycleScene(-1);
                  }
                  setState(() => _dragOffset = Offset.zero);
                },
                onHorizontalDragCancel: () => setState(() {
                  _dragging = false;
                  _dragOffset = Offset.zero;
                }),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final imgWidth = math.min(182.0, constraints.maxWidth * 0.50);
                    final imgHeight = imgWidth * 0.75;
                    return AnimatedBuilder(
                      animation: Listenable.merge([_float, _pulse]),
                      builder: (context, _) {
                        final t = motionOn ? _float.value * math.pi * 2 : 0.0;
                        final bobY = motionOn ? math.sin(t) * 3.5 : 0.0;
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            // Concentric pulsing rings behind the illustration.
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _HeroRingsPainter(
                                  ink: LoginBrand.white,
                                  accent: LoginBrand.gold,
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
                                    color: LoginBrand.black,
                                    borderRadius: BorderRadius.circular(Radii.md + 2),
                                    border: Border.all(
                                      color: LoginBrand.gold.withValues(alpha: 0.62),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: LoginBrand.gold.withValues(alpha: 0.22),
                                        blurRadius: 18,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(Radii.md + 0.5),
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
                                        // Subtle edge vignette so the illustration melts into the black stage.
                                        DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: RadialGradient(
                                              radius: 0.94,
                                              colors: [
                                                Colors.transparent,
                                                LoginBrand.black.withValues(alpha: 0.34),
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
                                stageSize: Size(constraints.maxWidth, 148),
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
        const SizedBox(height: 6),

        // Interactive scene indicator pills.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final s in LoginHeroScene.values) ...[
              if (s.index > 0) const SizedBox(width: 6),
              _SceneDot(
                active: s == _scene,
                onTap: () => _selectScene(s),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),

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
                  style: const TextStyle(
                    fontFamily: Fonts.display,
                    fontWeight: FontWeight.w700,
                    fontSize: 16.5,
                    height: 1.18,
                    color: LoginBrand.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: Fonts.body,
                    fontSize: 12.5,
                    height: 1.35,
                    color: LoginBrand.white.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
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
    final angle = phase + spec.phase;
    final floatDx = math.cos(angle * 0.9) * 2.5;
    final floatDy = math.sin(angle) * 3.5;
    final tilt = math.sin(angle * 0.7) * 0.06;

    // Anchor inside the stage with safe edge margin so chips stay well separated.
    final usableW = math.max(0.0, stageSize.width - 44);
    final usableH = math.max(0.0, stageSize.height - 40);
    final baseDx = spec.alignment.x * (usableW / 2);
    final baseDy = spec.alignment.y * (usableH / 2);

    final pop = justTapped > 0 ? math.sin(justTapped * math.pi) * 0.14 : 0.0;
    final scale = (active ? 1.10 : 0.94) + pop;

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
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: active
                      ? LoginBrand.gold
                      : LoginBrand.charcoal.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: active ? LoginBrand.goldBright : LoginBrand.white.withValues(alpha: 0.18),
                    width: active ? 1.5 : 1.0,
                  ),
                  boxShadow: [
                    if (active)
                      BoxShadow(
                        color: LoginBrand.gold.withValues(alpha: 0.42),
                        blurRadius: 14,
                        spreadRadius: 1,
                      )
                    else
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                  ],
                ),
                child: Icon(
                  spec.icon,
                  size: 18,
                  color: active ? LoginBrand.black : LoginBrand.white.withValues(alpha: 0.9),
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
  const _SceneDot({required this.active, required this.onTap});

  final bool active;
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
            color: active ? LoginBrand.gold : LoginBrand.white.withValues(alpha: 0.28),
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

    for (final (radius, alpha) in [(64.0, 0.12), (88.0, 0.08), (112.0, 0.04)]) {
      final pulse = radius + math.sin(phase + radius * 0.04) * 2.0;
      ringPaint.color = ink.withValues(alpha: alpha);
      canvas.drawCircle(center, pulse, ringPaint);
    }

    // Orbiting highlight sparkles on the outer ring.
    final dotPaint = Paint()..color = accent.withValues(alpha: 0.8);
    for (var i = 0; i < 3; i++) {
      final a = phase * 0.5 + i * (math.pi * 2 / 3);
      final pos = center + Offset(math.cos(a) * 88, math.sin(a) * 60);
      canvas.drawCircle(pos, 2.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_HeroRingsPainter old) =>
      old.ink != ink || old.accent != accent || old.phase != phase || old.parallaxX != parallaxX;
}
