import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/context_ext.dart';
import '../application/session.dart';
import 'change_password_form.dart';

/// Forced after an office-set password (`must_change_password`). Cannot be skipped;
/// the only other way out is signing out.
class ChangePasswordScreen extends ConsumerWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return PopScope(
      canPop: false,
      child: Scaffold(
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Spacing.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.mustChangePasswordMessage, style: context.text.bodyLarge),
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
        ),
      ),
    );
  }
}
