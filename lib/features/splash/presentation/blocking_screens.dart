import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/colors.dart';
import '../../../core/config.dart';
import '../../../core/widgets/context_ext.dart';
import '../../auth/application/app_config.dart';
import 'splash_screen.dart';

Future<void> openStore() async {
  final url = Uri.parse(defaultTargetPlatform == TargetPlatform.iOS ? AppConfig.appStoreUrl : AppConfig.playStoreUrl);
  await launchUrl(url, mode: LaunchMode.externalApplication);
}

class _BlockingLayout extends StatelessWidget {
  const _BlockingLayout({required this.icon, required this.title, required this.message, required this.action});

  final IconData icon;
  final String title;
  final String message;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BrandColors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            children: [
              const Spacer(),
              const BrandMark(size: 0.8),
              const SizedBox(height: Spacing.xl),
              Icon(icon, color: BrandColors.mint, size: 40),
              const SizedBox(height: Spacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.text.headlineSmall?.copyWith(color: BrandColors.white),
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.text.bodyLarge?.copyWith(color: BrandColors.white.withValues(alpha: 0.75)),
              ),
              const Spacer(),
              SizedBox(width: double.infinity, child: action),
            ],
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
        title: l.updateRequiredTitle,
        message: l.updateRequiredMessage,
        action: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: BrandColors.mint, foregroundColor: BrandColors.onMint),
          onPressed: openStore,
          child: Text(defaultTargetPlatform == TargetPlatform.iOS ? l.openAppStore : l.openPlayStore),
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
        title: l.maintenanceTitle,
        message: l.maintenanceMessage,
        action: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: BrandColors.mint, foregroundColor: BrandColors.onMint),
          onPressed: () {
            ref.invalidate(appConfigProvider);
            context.go(Routes.splash);
          },
          child: Text(l.retry),
        ),
      ),
    );
  }
}
