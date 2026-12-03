import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/colors.dart';
import '../../../core/data/providers.dart';
import '../../../core/utils/version.dart';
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
    return const Scaffold(
      backgroundColor: BrandColors.black,
      body: Center(child: BrandMark()),
    );
  }
}

/// "BB Academy" wordmark used on the splash, login and blocking screens.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.onDark = true, this.size = 1});

  final bool onDark;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'BB Academy Parent',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76 * size,
            height: 76 * size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: BrandColors.mint,
              borderRadius: BorderRadius.circular(22 * size),
            ),
            child: Text(
              'BB',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontWeight: FontWeight.w700,
                fontSize: 34 * size,
                color: BrandColors.onMint,
                letterSpacing: -1,
              ),
            ),
          ),
          SizedBox(height: 14 * size),
          Text(
            'BB Academy',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: 'SpaceGrotesk',
              fontWeight: FontWeight.w700,
              fontSize: 24 * size,
              color: onDark ? BrandColors.white : BrandColors.black,
            ),
          ),
          Text(
            'Parent',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              fontSize: 14 * size,
              color: onDark ? BrandColors.mint : BrandColors.onMint,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}
