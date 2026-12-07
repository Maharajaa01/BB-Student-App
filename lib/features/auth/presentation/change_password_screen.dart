import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/animations/entrance.dart';
import '../../../design/components/surfaces.dart';
import '../application/session.dart';
import 'change_password_form.dart';

/// Forced after an office-set password (`must_change_password`). Cannot be skipped;
/// the only other way out is signing out.
class ChangePasswordScreen extends ConsumerWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.palette;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: p.background,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(l.setYourPassword),
          actions: [
            TextButton(
              onPressed: () => ref.read(sessionProvider.notifier).signOut(),
              child: Text(l.signOut),
            ),
          ],
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Spacing.maxContentWidth),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Spacing.screen),
                child: Entrance(
                  child: AppSurface(
                    elevated: true,
                    padding: EdgeInsets.zero,
                    radius: Radii.lg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          height: 4.5,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [p.inkBand, p.highlighter, p.inkBand],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(Spacing.lg - 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: p.highlighter.withValues(alpha: p.isDark ? 0.2 : 0.16),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      Icons.lock_reset_rounded,
                                      size: 22,
                                      color: p.isDark ? p.highlighter : p.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(l.setYourPassword, style: context.text.titleLarge),
                                  ),
                                ],
                              ),
                              const SizedBox(height: Spacing.sm),
                              Text(l.mustChangePasswordMessage, style: context.text.bodyMedium?.copyWith(color: p.textSecondary)),
                              const SizedBox(height: Spacing.lg),
                              ChangePasswordForm(
                                submitLabel: l.savePassword,
                                onChanged: (_) async {
                                  context.showSnack(l.passwordChanged);
                                  await ref.read(sessionProvider.notifier).passwordChanged();
                                },
                              ),
                            ],
                          ),
                        ),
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
