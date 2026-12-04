import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/data/providers.dart';
import '../../../core/utils/version.dart';
import '../../../core/widgets/context_ext.dart';
import '../../auth/application/app_config.dart';
import '../../auth/application/session.dart';
import '../../home/application/children.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    // A config that cannot be fetched (offline) does not block a signed-in
    // parent from their saved data.
    final config = await ref
        .read(appConfigProvider.future)
        .timeout(const Duration(seconds: 12))
        .then<Object?>((c) => c, onError: (Object _) => null);
    if (!mounted) return;

    if (config != null) {
      final c = ref.read(appConfigProvider).value;
      if (c != null && c.maintenance) return context.go(Routes.maintenance);
      if (ref.read(updateStatusProvider) == UpdateStatus.required) return context.go(Routes.update);
    }

    final session = ref.read(sessionProvider);
    if (!session.signedIn) return context.go(Routes.login);

    final launchStudent = ref.read(notificationsProvider).launchStudent;
    if (launchStudent != null) {
      await ref.read(selectedChildIdProvider.notifier).select(launchStudent);
      ref.read(notificationsProvider).launchStudent = null;
    }
    if (!mounted) return;
    context.go(session.mustChangePassword ? Routes.changePassword : Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const mark = BrandMark();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: p.inkBand,
        body: Center(
          child: !Motion.enabled(context)
              ? mark
              : TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Motion.slow * 2,
                  curve: Motion.emphasized,
                  builder: (context, t, child) => Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
                  ),
                  child: mark,
                ),
        ),
      ),
    );
  }
}

/// Paints [child] with the app's dark theme, so palette-driven components
/// (IconBadge, AppSurface, text styles, `context.palette`) read correctly on
/// the ink-navy band in both Light and Dark mode.
class OnInkBand extends StatelessWidget {
  const OnInkBand({super.key, required this.child});

  final Widget child;

  static final ThemeData _dark = AppTheme.dark();

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).brightness == Brightness.dark) return child;
    return Theme(data: _dark, child: child);
  }
}

/// The academy's round logo with its yellow ring.
class AcademyLogo extends StatelessWidget {
  const AcademyLogo({super.key, this.size = 112, this.glow = true});

  final double size;

  /// A soft highlighter-yellow halo, for use on the ink band.
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: p.inkBand,
        boxShadow: glow
            ? [
                BoxShadow(
                  color: p.highlighter.withValues(alpha: 0.28),
                  blurRadius: size * 0.45,
                  spreadRadius: size * 0.02,
                ),
              ]
            : [BoxShadow(color: p.shadow.withValues(alpha: 0.2), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/bb_logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}

/// Logo plus the "BB Academy" name, used on the splash, login and blocking screens.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.onDark = true, this.size = 1});

  /// True on the ink band; false on paper.
  final bool onDark;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: 'BB Academy',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AcademyLogo(size: 120 * size, glow: onDark),
          SizedBox(height: 20 * size),
          Text(
            'BB Academy',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: Fonts.display,
              fontWeight: FontWeight.w700,
              fontSize: 28 * size,
              letterSpacing: -0.4,
              color: onDark ? p.onInkBand : p.textPrimary,
            ),
          ),
          SizedBox(height: 6 * size),
          Container(
            width: 36 * size,
            height: 3,
            decoration: BoxDecoration(color: p.highlighter, borderRadius: BorderRadius.circular(2)),
          ),
        ],
      ),
    );
  }
}
