import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/widgets/context_ext.dart';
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
    if (!(_form.currentState?.validate() ?? false)) return;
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
      if (mounted) setState(() => _error = context.errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final toggle = IconButton(
      tooltip: _obscure ? l.showPassword : l.hidePassword,
      onPressed: () => setState(() => _obscure = !_obscure),
      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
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
              decoration: InputDecoration(labelText: l.currentPassword, suffixIcon: toggle),
              validator: (v) => (v ?? '').isEmpty ? l.passwordRequired : null,
            ),
            const SizedBox(height: Spacing.md),
            TextFormField(
              controller: _next,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(labelText: l.newPassword, helperText: l.passwordHint),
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
              decoration: InputDecoration(labelText: l.confirmPassword),
              validator: (v) => v != _next.text ? l.passwordMismatch : null,
              onFieldSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...[
              const SizedBox(height: Spacing.md),
              Semantics(
                liveRegion: true,
                child: Text(_error!, style: context.text.bodyMedium?.copyWith(color: context.colors.error)),
              ),
            ],
            const SizedBox(height: Spacing.lg),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator.adaptive(strokeWidth: 2.5))
                  : Text(widget.submitLabel ?? l.changePassword),
            ),
          ],
        ),
      ),
    );
  }
}
