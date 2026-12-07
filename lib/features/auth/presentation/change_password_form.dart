import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/components/press_scale.dart';
import '../data/auth_repository.dart';

const minPasswordLength = 6;

/// Client-side checks before the server's own (which may refuse more).
String? validateNewPassword(String? value, {required String tooShort}) {
  if ((value ?? '').length < minPasswordLength) return tooShort;
  return null;
}

/// Current / new / confirm, used by the forced screen and by Settings.
class ChangePasswordForm extends ConsumerStatefulWidget {
  const ChangePasswordForm({super.key, required this.onChanged, this.submitLabel});

  /// Called with how many other phones were signed out.
  final Future<void> Function(int otherDevicesSignedOut) onChanged;
  final String? submitLabel;

  @override
  ConsumerState<ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends ConsumerState<ChangePasswordForm> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_form.currentState?.validate() ?? false)) {
      await HapticFeedback.mediumImpact();
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final signedOut =
          await ref.read(authRepositoryProvider).changePassword(current: _current.text, next: _next.text);
      _current.clear();
      _next.clear();
      _confirm.clear();
      await widget.onChanged(signedOut);
    } on ApiException catch (e) {
      await HapticFeedback.mediumImpact();
      if (mounted) setState(() => _error = context.errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final fast = Motion.of(context, Motion.fast);
    final normal = Motion.of(context, Motion.normal);
    final toggle = IconButton(
      tooltip: _obscure ? l.showPassword : l.hidePassword,
      onPressed: () {
        HapticFeedback.selectionClick();
        setState(() => _obscure = !_obscure);
      },
      icon: AnimatedSwitcher(
        duration: fast,
        transitionBuilder: (child, anim) => ScaleTransition(
          scale: anim,
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: Icon(
          _obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded,
          key: ValueKey(_obscure),
        ),
      ),
    );
    return AutofillGroup(
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _current,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(
                labelText: l.currentPassword,
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                suffixIcon: toggle,
              ),
              validator: (v) => (v ?? '').isEmpty ? l.passwordRequired : null,
            ),
            const SizedBox(height: Spacing.md),
            TextFormField(
              controller: _next,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                labelText: l.newPassword,
                helperText: l.passwordHint,
                prefixIcon: const Icon(Icons.key_rounded, size: 20),
              ),
              validator: (v) {
                final tooShort = validateNewPassword(v, tooShort: l.passwordTooShort);
                if (tooShort != null) return tooShort;
                if (v == _current.text) return l.passwordSameAsOld;
                return null;
              },
            ),
            const SizedBox(height: Spacing.md),
            TextFormField(
              controller: _confirm,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                labelText: l.confirmPassword,
                prefixIcon: const Icon(Icons.verified_outlined, size: 20),
              ),
              validator: (v) => v != _next.text ? l.passwordMismatch : null,
              onFieldSubmitted: (_) => _submit(),
            ),
            AnimatedSize(
              duration: normal,
              curve: Motion.standard,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: normal,
                child: _error == null
                    ? const SizedBox(width: double.infinity, key: ValueKey('no-error'))
                    : Padding(
                        key: ValueKey(_error),
                        padding: const EdgeInsets.only(top: Spacing.md),
                        child: Semantics(
                          liveRegion: true,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: p.tint(p.red),
                              borderRadius: BorderRadius.circular(Radii.md),
                              border: Border.all(color: p.red.withValues(alpha: 0.28)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.error_outline_rounded, size: 18, color: p.red),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _error!,
                                    style: context.text.bodyMedium?.copyWith(color: p.ink(p.red)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: Spacing.lg),
            PressScale(
              child: FilledButton(
                onPressed: _busy ? null : _submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card)),
                ),
                child: AnimatedSwitcher(
                  duration: fast,
                  child: _busy
                      ? const SizedBox.square(
                          key: ValueKey('busy'),
                          dimension: 22,
                          child: CircularProgressIndicator.adaptive(strokeWidth: 2.5),
                        )
                      : Text(widget.submitLabel ?? l.changePassword, key: const ValueKey('label')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
