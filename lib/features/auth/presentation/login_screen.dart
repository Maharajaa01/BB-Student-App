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
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _obscure = true;
  bool _staff = false;
  bool _busy = false;
  String? _error;
  int _lockSeconds = 0;
  Timer? _lockTimer;

  @override
  void dispose() {
    _mobile.dispose();
    _username.dispose();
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
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final auth = ref.read(authRepositoryProvider);
      if (_staff) {
        final result = await auth.staffLogin(username: _username.text, password: _password.text);
        await ref.read(sessionProvider.notifier).signInStaff(result);
      } else {
        final mobile = normalizeMobile(_mobile.text)!;
        final result = await auth.login(mobile: mobile, password: _password.text);
        await ref.read(sessionProvider.notifier).signIn(result);
      }
      // The router moves on to Home, Change Password or the staff board.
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
    // OTP is a parent sign-in mode; staff always use their desk password.
    final otp = !_staff && (config?.isOtp ?? false);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            children: [
              _Hero(tagline: l.loginTagline),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      Spacing.lg,
                      Spacing.xl,
                      Spacing.lg,
                      Spacing.lg + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: AutofillGroup(
                      child: Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SegmentedButton<bool>(
                              segments: [
                                ButtonSegment(
                                  value: false,
                                  icon: const Icon(Icons.family_restroom_rounded),
                                  label: Text(l.loginAsParent),
                                ),
                                ButtonSegment(
                                  value: true,
                                  icon: const Icon(Icons.badge_outlined),
                                  label: Text(l.loginAsStaff),
                                ),
                              ],
                              selected: {_staff},
                              showSelectedIcon: false,
                              onSelectionChanged: _busy
                                  ? null
                                  : (s) => setState(() {
                                      _staff = s.first;
                                      _error = null;
                                      _form.currentState?.reset();
                                    }),
                            ),
                            const SizedBox(height: Spacing.lg),
                            Text(l.loginTitle, style: context.text.headlineMedium),
                            const SizedBox(height: 6),
                            Text(
                              _staff ? l.staffLoginSubtitle : l.loginSubtitle,
                              style: context.text.bodyMedium?.copyWith(color: context.appColors.textSecondary),
                            ),
                            const SizedBox(height: Spacing.lg),
                            if (notice != null && _error == null) ...[
                              _Banner(text: notice, icon: Icons.info_outline_rounded),
                              const SizedBox(height: Spacing.md),
                            ],
                            if (_staff)
                              TextFormField(
                                key: const ValueKey('staff-username'),
                                controller: _username,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                autofillHints: const [AutofillHints.username],
                                decoration: InputDecoration(
                                  labelText: l.staffUsername,
                                  prefixIcon: Icon(
                                    Icons.person_outline_rounded,
                                    size: 20,
                                    color: context.appColors.textSecondary,
                                  ),
                                ),
                                validator: (v) => (v ?? '').trim().isEmpty ? l.staffUsernameRequired : null,
                                onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                              )
                            else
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
                                    padding: const EdgeInsets.only(left: 14, right: 10),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.phone_iphone_rounded,
                                          size: 20,
                                          color: context.appColors.textSecondary,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '+91',
                                          style: context.text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                                        ),
                                        Container(
                                          width: 1,
                                          height: 22,
                                          margin: const EdgeInsets.only(left: 10),
                                          color: context.appColors.hairline,
                                        ),
                                      ],
                                    ),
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
                                  prefixIcon: Icon(
                                    Icons.lock_outline_rounded,
                                    size: 20,
                                    color: context.appColors.textSecondary,
                                  ),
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
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(56),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: _busy
                                  ? const SizedBox.square(
                                      dimension: 22,
                                      child: CircularProgressIndicator.adaptive(strokeWidth: 2.5),
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          _lockSeconds > 0 ? l.tryAgainIn(_lockSeconds) : (otp ? l.sendCode : l.signIn),
                                        ),
                                        if (_lockSeconds <= 0 && !otp) ...[
                                          const SizedBox(width: 8),
                                          const Icon(Icons.arrow_forward_rounded, size: 20),
                                        ],
                                      ],
                                    ),
                            ),
                            const SizedBox(height: Spacing.lg),
                            if (!_staff && config?.forgotPassword != null)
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
                            const SizedBox(height: Spacing.xl),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 1),
                                  child: Icon(
                                    Icons.verified_user_outlined,
                                    size: 16,
                                    color: context.appColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(child: Text(l.loginSecureNote, style: context.text.bodySmall)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Black brand header: the academy logo with a yellow halo, the name and a
/// one-line summary of what the app does. Faint rings echo the logo.
class _Hero extends StatelessWidget {
  const _Hero({required this.tagline});

  final String tagline;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: Container(
        width: double.infinity,
        color: BrandColors.black,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            for (final (d, a) in [(420.0, 0.06), (330.0, 0.09), (240.0, 0.13)])
              Positioned(
                top: top + 92 - d / 2,
                child: Container(
                  width: d,
                  height: d,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: BrandColors.logoYellow.withValues(alpha: a), width: 1.2),
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(Spacing.lg, top + 32, Spacing.lg, 36),
              child: Column(
                children: [
                  const BrandMark(),
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Text(
                      tagline,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontFamily: Fonts.body, fontSize: 14, height: 1.45, color: Color(0xFFBDBDB8)),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
            Expanded(
              child: Text(text, style: context.text.bodyMedium?.copyWith(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
