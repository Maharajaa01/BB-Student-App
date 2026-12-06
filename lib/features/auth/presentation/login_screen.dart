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
                              listenable: Listenable.merge([_mobileFocus, _passwordFocus, _mobile, _password]),
                              builder: (context, _) {
                                final mobileValid = normalizeMobile(_mobile.text) != null;
                                final passwordFilled = _password.text.isNotEmpty;
                                final allReady = mobileValid && (otp || passwordFilled);
                                final focused = _mobileFocus.hasFocus || _passwordFocus.hasFocus;
                                return _WelcomeBox(
                                  focused: focused,
                                  mobileFocused: _mobileFocus.hasFocus,
                                  passwordFocused: _passwordFocus.hasFocus,
                                  mobileValid: mobileValid,
                                  passwordFilled: passwordFilled,
                                  allReady: allReady,
                                  otp: otp,
                                  title: l.loginTitle,
                                  subtitle: l.loginSubtitle,
                                  child: AutofillGroup(
                                    child: Form(
                                      key: _form,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          if (notice != null && _error == null) ...[
                                            _Banner(text: notice, icon: Icons.info_outline_rounded),
                                            const SizedBox(height: Spacing.md),
                                          ],
                                          _FocusGlowField(
                                            focus: _mobileFocus,
                                            valid: mobileValid,
                                            child: TextFormField(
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
                                                fillColor: p.isDark
                                                    ? p.surfaceRaised
                                                    : p.surfaceSunken.withValues(alpha: _mobileFocus.hasFocus ? 0.3 : 0.55),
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
                                          ),
                                          const SizedBox(height: Spacing.md),
                                          if (!otp)
                                            _FocusGlowField(
                                              focus: _passwordFocus,
                                              valid: passwordFilled,
                                              child: TextFormField(
                                                controller: _password,
                                                focusNode: _passwordFocus,
                                                obscureText: _obscure,
                                                textInputAction: TextInputAction.done,
                                                autofillHints: const [AutofillHints.password],
                                                decoration: InputDecoration(
                                                  labelText: l.password,
                                                  fillColor: p.isDark
                                                      ? p.surfaceRaised
                                                      : p.surfaceSunken.withValues(
                                                          alpha: _passwordFocus.hasFocus ? 0.3 : 0.55,
                                                        ),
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
                                                        _obscure
                                                            ? Icons.visibility_rounded
                                                            : Icons.visibility_off_rounded,
                                                        key: ValueKey(_obscure),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                validator: (v) => (v ?? '').isEmpty ? l.passwordRequired : null,
                                                onFieldSubmitted: (_) => _submit(),
                                              ),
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
                                          PressScale(
                                            child: AnimatedContainer(
                                              duration: normal,
                                              curve: Motion.standard,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(Radii.card),
                                                boxShadow: allReady && !locked && !otp && !p.isDark
                                                    ? [
                                                        BoxShadow(
                                                          color: p.royalInk.withValues(alpha: 0.28),
                                                          blurRadius: 16,
                                                          offset: const Offset(0, 6),
                                                        ),
                                                      ]
                                                    : null,
                                              ),
                                              child: FilledButton(
                                                onPressed: otp || _busy || locked ? null : _submit,
                                                style: FilledButton.styleFrom(
                                                  minimumSize: const Size.fromHeight(56),
                                                  backgroundColor:
                                                      allReady && !locked && !otp && !p.isDark ? p.royalInk : null,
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
                                                                offset: allReady ? const Offset(0.18, 0) : Offset.zero,
                                                                duration: normal,
                                                                curve: Motion.spring,
                                                                child: const Icon(Icons.arrow_forward_rounded, size: 20),
                                                              ),
                                                            ],
                                                          ],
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
                              },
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

/// Elevated Welcome card container with top accent stripe, reactive header
/// badge, and two-step completion indicator.
class _WelcomeBox extends StatelessWidget {
  const _WelcomeBox({
    required this.focused,
    required this.mobileFocused,
    required this.passwordFocused,
    required this.mobileValid,
    required this.passwordFilled,
    required this.allReady,
    required this.otp,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final bool focused;
  final bool mobileFocused;
  final bool passwordFocused;
  final bool mobileValid;
  final bool passwordFilled;
  final bool allReady;
  final bool otp;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final normal = Motion.of(context, Motion.normal);
    final fast = Motion.of(context, Motion.fast);

    final (IconData badgeIcon, Color badgeHue) = switch ((allReady, passwordFocused, mobileFocused)) {
      (true, _, _) => (Icons.verified_user_rounded, p.green),
      (_, true, _) => (Icons.lock_open_rounded, p.purple),
      (_, _, true) => (Icons.phone_iphone_rounded, p.blue),
      _ => (Icons.family_restroom_rounded, p.blue),
    };

    return AppSurface(
      elevated: true,
      radius: Radii.hero - 4,
      padding: EdgeInsets.zero,
      borderColor: allReady
          ? p.green.withValues(alpha: 0.45)
          : focused
              ? p.royalInk.withValues(alpha: 0.4)
              : p.hairline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top gradient accent stripe.
          AnimatedContainer(
            duration: normal,
            height: 4.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: allReady
                    ? [p.green, p.safetyDeep, p.highlighter]
                    : [p.inkBand, p.royalInk, p.highlighter],
              ),
            ),
          ),

          // Tinted welcome header band with subtle geometric corner pattern.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  p.tint(badgeHue).withValues(alpha: p.isDark ? 0.16 : 0.08),
                  p.surface,
                ],
              ),
            ),
            child: CustomPaint(
              painter: _CardCornerPatternPainter(
                color: badgeHue.withValues(alpha: p.isDark ? 0.14 : 0.10),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.lg - 4, Spacing.lg - 4, Spacing.lg - 4, Spacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        PressScale(
                          scale: 0.9,
                          child: AnimatedContainer(
                            duration: normal,
                            curve: Motion.standard,
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: p.tint(badgeHue),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: badgeHue.withValues(alpha: focused || allReady ? 0.45 : 0.15),
                              ),
                            ),
                            child: AnimatedSwitcher(
                              duration: fast,
                              transitionBuilder: (c, anim) => ScaleTransition(
                                scale: anim,
                                child: FadeTransition(opacity: anim, child: c),
                              ),
                              child: Icon(
                                badgeIcon,
                                key: ValueKey(badgeIcon),
                                size: 23,
                                color: p.ink(badgeHue),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            title,
                            style: context.text.headlineMedium?.copyWith(color: p.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Spacing.sm),
                    Text(
                      subtitle,
                      style: context.text.bodyMedium?.copyWith(color: p.textSecondary),
                    ),
                    const SizedBox(height: Spacing.md - 4),
                    // Interactive 2-step form progress indicator.
                    Row(
                      children: [
                        Expanded(
                          child: _StepBar(
                            active: mobileFocused,
                            done: mobileValid,
                            activeColor: p.blue,
                            doneColor: p.green,
                          ),
                        ),
                        if (!otp) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StepBar(
                              active: passwordFocused,
                              done: passwordFilled,
                              activeColor: p.purple,
                              doneColor: p.green,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Form body.
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.lg - 4, 0, Spacing.lg - 4, Spacing.lg - 4),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({
    required this.active,
    required this.done,
    required this.activeColor,
    required this.doneColor,
  });

  final bool active;
  final bool done;
  final Color activeColor;
  final Color doneColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = done
        ? doneColor
        : active
            ? activeColor
            : p.hairline;
    return AnimatedContainer(
      duration: Motion.of(context, Motion.normal),
      curve: Motion.standard,
      height: 4,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
    );
  }
}

/// Wraps a form field with a soft focus halo when active.
class _FocusGlowField extends StatelessWidget {
  const _FocusGlowField({required this.focus, required this.valid, required this.child});

  final FocusNode focus;
  final bool valid;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final on = focus.hasFocus;
    final glowColor = valid ? p.green : p.blue;
    return AnimatedContainer(
      duration: Motion.of(context, Motion.fast),
      curve: Motion.standard,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.md),
        boxShadow: on && !p.isDark
            ? [
                BoxShadow(
                  color: glowColor.withValues(alpha: 0.14),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}

class _CardCornerPatternPainter extends CustomPainter {
  const _CardCornerPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const cols = 4;
    const rows = 3;
    const step = 12.0;
    final startX = size.width - (cols * step) - 10;
    const startY = 12.0;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (c < r) continue;
        canvas.drawCircle(Offset(startX + c * step, startY + r * step), 1.8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_CardCornerPatternPainter old) => old.color != color;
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
