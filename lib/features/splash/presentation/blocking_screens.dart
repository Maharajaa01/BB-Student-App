import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/config.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/animations/entrance.dart';
import '../../../design/components/press_scale.dart';
import '../../../design/components/surfaces.dart';
import '../../auth/application/app_config.dart';
import 'splash_screen.dart';

Future<void> openStore() async {
  final url = Uri.parse(defaultTargetPlatform == TargetPlatform.iOS ? AppConfig.appStoreUrl : AppConfig.playStoreUrl);
  await launchUrl(url, mode: LaunchMode.externalApplication);
}

/// The hero-band button of a blocking screen: company gold on black.
ButtonStyle _inkButtonStyle(AppPalette p) => FilledButton.styleFrom(
      backgroundColor: p.highlighter,
      foregroundColor: p.onHighlighter,
      minimumSize: const Size.fromHeight(56),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card)),
    );

class _BlockingLayout extends StatelessWidget {
  const _BlockingLayout({
    required this.icon,
    required this.hue,
    required this.title,
    required this.message,
    required this.action,
  });

  final IconData icon;

  /// The badge hue, picked from the on-band (dark) palette.
  final Color Function(AppPalette p) hue;
  final String title;
  final String message;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: p.inkBand,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, viewport) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: viewport.maxHeight),
                child: IntrinsicHeight(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: Spacing.maxContentWidth),
                      child: Padding(
                        padding: const EdgeInsets.all(Spacing.lg),
                        child: OnInkBand(
                          child: Builder(
                            builder: (context) {
                              final ink = context.palette;
                              return Column(
                                children: [
                                  const Spacer(),
                                  const Entrance(child: BrandMark(size: 0.8)),
                                  const SizedBox(height: Spacing.xl),
                                  Entrance(
                                    index: 1,
                                    child: IconBadge(icon: icon, hue: hue(ink), size: 64),
                                  ),
                                  const SizedBox(height: Spacing.md),
                                  Entrance(
                                    index: 2,
                                    child: Text(
                                      title,
                                      textAlign: TextAlign.center,
                                      style: context.text.headlineSmall?.copyWith(color: p.onInkBand),
                                    ),
                                  ),
                                  const SizedBox(height: Spacing.sm),
                                  Entrance(
                                    index: 3,
                                    child: Text(
                                      message,
                                      textAlign: TextAlign.center,
                                      style: context.text.bodyLarge?.copyWith(
                                        color: p.onInkBand.withValues(alpha: 0.75),
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  const SizedBox(height: Spacing.lg),
                                  Entrance(
                                    index: 4,
                                    child: SizedBox(width: double.infinity, child: PressScale(child: action)),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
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

/// Shown when this version is below `min_version`. Cannot be skipped.
class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return PopScope(
      canPop: false,
      child: _BlockingLayout(
        icon: Icons.system_update_rounded,
        hue: (p) => p.blue,
        title: l.updateRequiredTitle,
        message: l.updateRequiredMessage,
        action: FilledButton.icon(
          style: _inkButtonStyle(context.palette),
          onPressed: openStore,
          icon: const Icon(Icons.open_in_new_rounded, size: 20),
          label: Text(defaultTargetPlatform == TargetPlatform.iOS ? l.openAppStore : l.openPlayStore),
        ),
      ),
    );
  }
}

class MaintenanceScreen extends ConsumerWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return PopScope(
      canPop: false,
      child: _BlockingLayout(
        icon: Icons.construction_rounded,
        hue: (p) => p.orange,
        title: l.maintenanceTitle,
        message: l.maintenanceMessage,
        action: FilledButton.icon(
          style: _inkButtonStyle(context.palette),
          onPressed: () {
            ref.invalidate(appConfigProvider);
            context.go(Routes.splash);
          },
          icon: const Icon(Icons.refresh_rounded, size: 20),
          label: Text(l.retry),
        ),
      ),
    );
  }
}
