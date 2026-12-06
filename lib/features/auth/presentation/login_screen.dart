import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../design/animations/entrance.dart';
import '../../../design/components/press_scale.dart';
import '../../../design/components/surfaces.dart';
import '../application/app_config.dart';
import '../application/session.dart';
import '../data/auth_repository.dart';
import 'login_hero.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with SingleTickerProviderStateMixin {
  final _form = GlobalKey<FormState>();
  final _mobile = TextEditingController();
  final _password = TextEditingController();
  final _mobileFocus = FocusNode();
  final _passwordFocus = FocusNode();
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 460));
  bool _obscure = true;
  bool _busy = false;
  String? _error;
  int _lockSeconds = 0;
  Timer? _lockTimer;

  @override
  void dispose() {
    _mobile.dispose();
    _password.dispose();
    _mobileFocus.dispose();
    _passwordFocus.dispose();
    _shake.dispose();
    _lockTimer?.cancel();
    super.dispose();
  }

  bool get _otp => ref.read(appConfigProvider).value?.isOtp ?? false;

  void _startLock() {
    _lockTimer?.cancel();
    setState(() => _lockSeconds = 60);
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _lockSeconds--);
      if (_lockSeconds <= 0) t.cancel();
    });
  }

  /// A short side-to-side shake of the form, and a buzz, when something is wrong.
  void _nudge() {
    HapticFeedback.mediumImpact();
    if (Motion.enabled(context)) _shake.forward(from: 0);
  }

  Future<void> _submit() async {
    // Code sign-in is not available yet, and nothing runs twice or while locked.
    if (_otp || _busy || _lockSeconds > 0) return;
    FocusScope.of(context).unfocus();
    if (!(_form.currentState?.validate() ?? false)) return _nudge();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final auth = ref.read(authRepositoryProvider);
      final mobile = normalizeMobile(_mobile.text)!;
      final result = await auth.login(mobile: mobile, password: _password.text);
      await ref.read(sessionProvider.notifier).signIn(result);
      // The router moves on to Home or Change Password.
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.kind == ApiErrorKind.rateLimited) _startLock();
      setState(() => _error = context.errorText(e));
      _nudge();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Next / Done on the mobile field. In code (OTP) mode there is no password
  /// field to move to, so check the number and leave the notice in view
  /// instead of focusing a node that is not in the tree.
  void _mobileSubmitted() {
    if (!_otp) return _passwordFocus.requestFocus();
    FocusScope.of(context).unfocus();
    if (!(_form.currentState?.validate() ?? false)) _nudge();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final config = ref.watch(appConfigProvider).value;
    final notice = ref.watch(sessionProvider.select((s) => s.notice));
    final otp = config?.isOtp ?? false;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final locked = _lockSeconds > 0;
    final normal = Motion.of(context, Motion.normal);
    final fast = Motion.of(context, Motion.fast);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: p.background,
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            children: [
              LoginHero(compact: keyboardOpen),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: Spacing.maxContentWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      Spacing.screen,
                      Spacing.md,
                      Spacing.screen,
                      Spacing.lg + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Entrance(
                          index: 1,
                          child: _Shake(
                            animation: _shake,
                            child: ListenableBuilder(
                              listenable: Listenable.merge([_mobileFocus, _passwordFocus]),
                              builder: (context, child) {
                                final focused = _mobileFocus.hasFocus || _passwordFocus.hasFocus;
                                return AppSurface(
                                  elevated: true,
                                  borderColor: focused ? p.primary.withValues(alpha: 0.34) : p.hairline,
                                  padding: const EdgeInsets.all(Spacing.lg - 4),
                                  child: child!,
                                );
                              },
                              child: AutofillGroup(
                                child: Form(
                                  key: _form,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          IconBadge(icon: Icons.family_restroom_rounded, hue: p.blue, size: 44),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              l.loginTitle,
                                              style: context.text.headlineMedium?.copyWith(color: p.textPrimary),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: Spacing.sm),
                                      Text(
                                        l.loginSubtitle,
                                        style: context.text.bodyMedium?.copyWith(color: p.textSecondary),
                                      ),
                                      const SizedBox(height: Spacing.lg),
                                      if (notice != null && _error == null) ...[
                                        _Banner(text: notice, icon: Icons.info_outline_rounded),
                                        const SizedBox(height: Spacing.md),
                                      ],
                                      TextFormField(
                                        controller: _mobile,
                                        focusNode: _mobileFocus,
                                        keyboardType: TextInputType.phone,
                                        textInputAction: otp ? TextInputAction.done : TextInputAction.next,
                                        autofillHints: const [AutofillHints.telephoneNumberNational],
                                        inputFormatters: [
                                          FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]')),
                                          LengthLimitingTextInputFormatter(16),
                                        ],
                                        decoration: InputDecoration(
                                          labelText: l.mobileNumber,
                                          prefixIcon: _FieldPrefix(
                                            focus: _mobileFocus,
                                            icon: Icons.phone_iphone_rounded,
                                            dialCode: '+91',
                                          ),
                                          prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                                          suffixIcon: _MobileProgressSuffix(controller: _mobile),
                                          suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                                        ),
                                        validator: (v) => normalizeMobile(v ?? '') == null ? l.mobileInvalid : null,
                                        onFieldSubmitted: (_) => _mobileSubmitted(),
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
                                            prefixIcon: _FieldPrefix(
                                              focus: _passwordFocus,
                                              icon: Icons.lock_outline_rounded,
                                            ),
                                            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                                            suffixIcon: IconButton(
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
                                            ),
                                          ),
                                          validator: (v) => (v ?? '').isEmpty ? l.passwordRequired : null,
                                          onFieldSubmitted: (_) => _submit(),
                                        )
                                      else
                                        _Banner(text: l.otpComingSoon, icon: Icons.schedule_rounded),
                                      AnimatedSize(
                                        duration: normal,
                                        curve: Motion.standard,
                                        alignment: Alignment.topCenter,
                                        child: AnimatedSwitcher(
                                          duration: normal,
                                          layoutBuilder: _topLeftStack,
                                          child: _error == null
                                              ? const SizedBox(width: double.infinity, key: ValueKey('no-error'))
                                              : Padding(
                                                  key: ValueKey(_error),
                                                  padding: const EdgeInsets.only(top: Spacing.md),
                                                  child: _Banner(
                                                    text: _error!,
                                                    icon: Icons.error_outline_rounded,
                                                    danger: true,
                                                  ),
                                                ),
                                        ),
                                      ),
                                      const SizedBox(height: Spacing.lg),
                                      ListenableBuilder(
                                        listenable: Listenable.merge([_mobile, _password]),
                                        builder: (context, _) {
                                          final ready = normalizeMobile(_mobile.text) != null &&
                                              (_otp || _password.text.isNotEmpty);
                                          return PressScale(
                                            child: FilledButton(
                                              onPressed: otp || _busy || locked ? null : _submit,
                                              style: FilledButton.styleFrom(
                                                minimumSize: const Size.fromHeight(56),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(Radii.card),
                                                ),
                                              ),
                                              child: AnimatedSwitcher(
                                                duration: fast,
                                                child: _busy
                                                    ? SizedBox.square(
                                                        key: const ValueKey('busy'),
                                                        dimension: 22,
                                                        child: CircularProgressIndicator.adaptive(
                                                          strokeWidth: 2.5,
                                                          valueColor: AlwaysStoppedAnimation(p.primary),
                                                        ),
                                                      )
                                                    : Row(
                                                        key: const ValueKey('label'),
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          Flexible(
                                                            child: Text(
                                                              locked
                                                                  ? l.tryAgainIn(_lockSeconds)
                                                                  : (otp ? l.sendCode : l.signIn),
                                                              overflow: TextOverflow.ellipsis,
                                                            ),
                                                          ),
                                                          if (!locked && !otp) ...[
                                                            const SizedBox(width: 8),
                                                            AnimatedSlide(
                                                              offset: ready ? const Offset(0.18, 0) : Offset.zero,
                                                              duration: normal,
                                                              curve: Motion.spring,
                                                              child: const Icon(Icons.arrow_forward_rounded, size: 20),
                                                            ),
                                                          ],
                                                        ],
                                                      ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: Spacing.lg),
                        Entrance(
                          index: 2,
                          child: _Footer(forgotPassword: config?.forgotPassword, supportMobile: config?.supportMobile),
                        ),
                      ],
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

/// Keeps outgoing and incoming children pinned top-left, so a text swap
/// never jumps to the centre.
Widget _topLeftStack(Widget? current, List<Widget> previous) =>
    Stack(alignment: Alignment.topLeft, children: [...previous, ?current]);

/// Shakes [child] side to side as [animation] runs from 0 to 1.
class _Shake extends AnimatedWidget {
  const _Shake({required Animation<double> animation, required this.child}) : super(listenable: animation);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    if (t == 0 || t == 1) return child;
    final dx = math.sin(t * math.pi * 6) * 10 * (1 - t);
    return Transform.translate(offset: Offset(dx, 0), child: child);
  }
}

/// Live digit-count pill / checkmark inside the mobile number field.
class _MobileProgressSuffix extends StatelessWidget {
  const _MobileProgressSuffix({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final duration = Motion.of(context, Motion.fast);
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final raw = value.text;
        final digits = raw.replaceAll(RegExp(r'\D'), '');
        final valid = normalizeMobile(raw) != null;
        if (digits.isEmpty) return const SizedBox.shrink();
        final shownCount = digits.length > 10 && digits.startsWith('91') ? digits.length - 2 : digits.length;
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: AnimatedSwitcher(
            duration: duration,
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: valid
                ? Icon(
                    Icons.check_circle_rounded,
                    key: const ValueKey('valid'),
                    size: 20,
                    color: p.green,
                  )
                : Container(
                    key: const ValueKey('count'),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: p.tint(p.blue),
                      borderRadius: BorderRadius.circular(Radii.pill),
                    ),
                    child: Text(
                      '${shownCount.clamp(0, 10)}/10',
                      style: context.text.labelSmall?.copyWith(
                        color: p.ink(p.blue),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}

/// A field's leading icon (and dial code) that takes the primary colour
/// and gently scales up while the field has focus.
class _FieldPrefix extends StatelessWidget {
  const _FieldPrefix({required this.focus, required this.icon, this.dialCode});

  final FocusNode focus;
  final IconData icon;
  final String? dialCode;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final duration = Motion.of(context, Motion.fast);
    return ListenableBuilder(
      listenable: focus,
      builder: (context, _) {
        final on = focus.hasFocus;
        return Padding(
          padding: EdgeInsets.only(left: 14, right: dialCode == null ? 12 : 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: on ? 1.12 : 1.0,
                duration: duration,
                curve: Motion.spring,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: on ? p.primary : p.textSecondary),
                  duration: duration,
                  builder: (context, c, _) => Icon(icon, size: 20, color: c),
                ),
              ),
              if (dialCode != null) ...[
                const SizedBox(width: 8),
                Text(
                  dialCode!,
                  style: context.text.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: p.textPrimary),
                ),
                AnimatedContainer(
                  duration: duration,
                  width: on ? 1.5 : 1,
                  height: 22,
                  margin: const EdgeInsets.only(left: 10),
                  color: on ? p.primary : p.hairline,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.forgotPassword, required this.supportMobile});

  final String? forgotPassword;
  final String? supportMobile;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (forgotPassword != null)
          Text(
            forgotPassword!,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(color: p.textSecondary),
          ),
        if (supportMobile != null)
          Center(
            child: PressScale(
              child: TextButton.icon(
                onPressed: () => launchUrl(Uri(scheme: 'tel', path: supportMobile)),
                style: TextButton.styleFrom(foregroundColor: p.primary),
                icon: const Icon(Icons.call_rounded),
                label: Text(l.callAcademy),
              ),
            ),
          ),
        const SizedBox(height: Spacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(Icons.verified_user_rounded, size: 16, color: p.textSecondary),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(l.loginSecureNote, style: context.text.bodySmall?.copyWith(color: p.textSecondary)),
            ),
          ],
        ),
      ],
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
    final p = context.palette;
    final color = danger ? p.ink(p.red) : p.textPrimary;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: danger ? p.tint(p.red) : p.surfaceSunken,
          borderRadius: BorderRadius.circular(Radii.md),
          border: danger ? Border.all(color: p.red.withValues(alpha: 0.28)) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: danger ? p.red : p.textSecondary),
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
