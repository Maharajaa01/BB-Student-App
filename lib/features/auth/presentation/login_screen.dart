import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/colors.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/widgets/context_ext.dart';
import '../../splash/presentation/splash_screen.dart';
import '../application/app_config.dart';
import '../application/session.dart';
import '../data/auth_repository.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _mobile = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _obscure = true;
  bool _busy = false;
  String? _error;
  int _lockSeconds = 0;
  Timer? _lockTimer;

  @override
  void dispose() {
    _mobile.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    _lockTimer?.cancel();
    super.dispose();
  }

  void _startLock() {
    _lockTimer?.cancel();
    setState(() => _lockSeconds = 60);
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _lockSeconds--);
      if (_lockSeconds <= 0) t.cancel();
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_form.currentState?.validate() ?? false)) return;
    final mobile = normalizeMobile(_mobile.text)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(authRepositoryProvider).login(mobile: mobile, password: _password.text);
      await ref.read(sessionProvider.notifier).signIn(result);
      // The router moves on to Home or Change Password.
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.kind == ApiErrorKind.rateLimited) _startLock();
      setState(() => _error = context.errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final config = ref.watch(appConfigProvider).value;
    final notice = ref.watch(sessionProvider.select((s) => s.notice));
    final otp = config?.isOtp ?? false;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Spacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BrandMark(onDark: Theme.of(context).brightness == Brightness.dark, size: 0.85),
                      const SizedBox(height: Spacing.xl),
                      Text(l.loginTitle, style: context.text.headlineMedium),
                      const SizedBox(height: 4),
                      Text(l.loginSubtitle, style: context.text.bodyMedium?.copyWith(
                        color: context.appColors.textSecondary,
                      )),
                      const SizedBox(height: Spacing.lg),
                      if (notice != null && _error == null) ...[
                        _Banner(text: notice, icon: Icons.info_outline_rounded),
                        const SizedBox(height: Spacing.md),
                      ],
                      TextFormField(
                        controller: _mobile,
                        keyboardType: TextInputType.phone,
                        textInputAction: otp ? TextInputAction.done : TextInputAction.next,
                        autofillHints: const [AutofillHints.telephoneNumberNational],
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]')),
                          LengthLimitingTextInputFormatter(16),
                        ],
                        decoration: InputDecoration(
                          labelText: l.mobileNumber,
                          prefixIcon: Padding(
                            padding: const EdgeInsets.only(left: 16, right: 8),
                            child: Text('+91', style: context.text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                          ),
                          prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                        ),
                        validator: (v) => normalizeMobile(v ?? '') == null ? l.mobileInvalid : null,
                        onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                      ),
                      const SizedBox(height: Spacing.md),
                      if (!otp)
                        TextFormField(
                          controller: _password,
                          focusNode: _passwordFocus,
                          obscureText: _obscure,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          decoration: InputDecoration(
                            labelText: l.password,
                            suffixIcon: IconButton(
                              tooltip: _obscure ? l.showPassword : l.hidePassword,
                              onPressed: () => setState(() => _obscure = !_obscure),
                              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                            ),
                          ),
                          validator: (v) => (v ?? '').isEmpty ? l.passwordRequired : null,
                          onFieldSubmitted: (_) => _submit(),
                        )
                      else
                        _Banner(text: l.otpComingSoon, icon: Icons.schedule_rounded),
                      if (_error != null) ...[
                        const SizedBox(height: Spacing.md),
                        _Banner(text: _error!, icon: Icons.error_outline_rounded, danger: true),
                      ],
                      const SizedBox(height: Spacing.lg),
                      FilledButton(
                        onPressed: otp || _busy || _lockSeconds > 0 ? null : _submit,
                        child: _busy
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator.adaptive(strokeWidth: 2.5),
                              )
                            : Text(_lockSeconds > 0 ? l.tryAgainIn(_lockSeconds) : (otp ? l.sendCode : l.signIn)),
                      ),
                      const SizedBox(height: Spacing.lg),
                      if (config?.forgotPassword != null)
                        Text(
                          config!.forgotPassword!,
                          textAlign: TextAlign.center,
                          style: context.text.bodyMedium?.copyWith(color: context.appColors.textSecondary),
                        ),
                      if (config?.supportMobile != null)
                        Center(
                          child: TextButton.icon(
                            onPressed: () => launchUrl(Uri(scheme: 'tel', path: config!.supportMobile)),
                            icon: const Icon(Icons.call_rounded),
                            label: Text(l.callAcademy),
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
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.icon, this.danger = false});

  final String text;
  final IconData icon;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? BrandColors.danger : context.colors.onSurface;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: danger ? BrandColors.danger.withValues(alpha: 0.1) : context.colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: context.text.bodyMedium?.copyWith(color: color))),
          ],
        ),
      ),
    );
  }
}
