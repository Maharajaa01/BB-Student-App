import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../core/data/providers.dart';
import '../../core/widgets/context_ext.dart';

/// Explains the evening reminder, then shows the system prompt if the parent agrees.
Future<bool> askNotificationPermission(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final agreed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: ctx.appColors.mint, shape: BoxShape.circle),
              child: Icon(Icons.notifications_active_rounded, color: ctx.appColors.onMint, size: 32),
            ),
            const SizedBox(height: Spacing.md),
            Text(l.notifExplainerTitle, style: ctx.text.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: Spacing.sm),
            Text(l.notifExplainerBody, style: ctx.text.bodyLarge, textAlign: TextAlign.center),
            const SizedBox(height: Spacing.lg),
            FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.turnOnReminders)),
            const SizedBox(height: Spacing.sm),
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.notNow)),
          ],
        ),
      ),
    ),
  );
  if (agreed != true) return false;
  return ref.read(notificationsProvider).requestPermission();
}
