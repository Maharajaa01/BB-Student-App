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
import '../../splash/presentation/splash_screen.dart';
import '../application/app_config.dart';
import '../application/session.dart';
import '../data/auth_repository.dart';

/// Who the screen is speaking to. Both sign in with the parent's mobile
/// number and password; the choice changes the artwork and the guidance only.
enum _Audience { parent, student }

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
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );
  bool _obscure = true;
  bool _busy = false;
  String? _error;
  int _lockSeconds = 0;
  Timer? _lockTimer;
  _Audience _audience = _Audience.parent;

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
    final parent = _audience == _Audience.parent;
    final normal = Motion.of(context, Motion.normal);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: p.background,
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            children: [
              _Hero(
                compact: keyboardOpen,
                audience: _audience,
                onAudience: (a) => setState(() => _audience = a),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: Spacing.maxContentWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      Spacing.screen,
                      Spacing.lg,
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
                            child: AppSurface(
                              padding: const EdgeInsets.all(Spacing.lg - 4),
                              child: AutofillGroup(
                                child: Form(
                                  key: _form,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          AnimatedSwitcher(
                                            duration: normal,
                                            transitionBuilder: (child, a) => ScaleTransition(
                                              scale: a,
                                              child: FadeTransition(opacity: a, child: child),
                                            ),
                                            child: IconBadge(
                                              key: ValueKey(_audience),
                                              icon: parent ? Icons.family_restroom_rounded : Icons.school_rounded,
                                              hue: parent ? p.blue : p.purple,
                                              size: 44,
                                            ),
                                          ),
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
                                      AnimatedSize(
                                        duration: normal,
                                        curve: Motion.standard,
                                        alignment: Alignment.topCenter,
                                        child: AnimatedSwitcher(
                                          duration: normal,
                                          layoutBuilder: _topLeftStack,
                                          child: Text(
                                            parent ? l.loginSubtitle : l.loginStudentSubtitle,
                                            key: ValueKey(_audience),
                                            style: context.text.bodyMedium?.copyWith(color: p.textSecondary),
                                          ),
                                        ),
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
                                              onPressed: () => setState(() => _obscure = !_obscure),
                                              icon: AnimatedSwitcher(
                                                duration: Motion.of(context, Motion.fast),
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
                                      PressScale(
                                        child: FilledButton(
                                          onPressed: otp || _busy || locked ? null : _submit,
                                          style: FilledButton.styleFrom(
                                            minimumSize: const Size.fromHeight(56),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(Radii.card),
                                            ),
                                          ),
                                          child: AnimatedSwitcher(
                                            duration: Motion.of(context, Motion.fast),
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
                                                        const Icon(Icons.arrow_forward_rounded, size: 20),
                                                      ],
                                                    ],
                                                  ),
                                          ),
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
                        Entrance(index: 2, child: _Footer(forgotPassword: config?.forgotPassword, supportMobile: config?.supportMobile)),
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
Widget _topLeftStack(Widget? current, List<Widget> previous) => Stack(
      alignment: Alignment.topLeft,
      children: [...previous, ?current],
    );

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

/// A field's leading icon (and dial code) that takes the primary colour
/// while the field has focus.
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
              TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: on ? p.primary : p.textSecondary),
                duration: duration,
                builder: (context, c, _) => Icon(icon, size: 20, color: c),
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
            child: TextButton.icon(
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: supportMobile)),
              style: TextButton.styleFrom(foregroundColor: p.primary),
              icon: const Icon(Icons.call_rounded),
              label: Text(l.callAcademy),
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

/// The ink-navy hero: brand mark, the parent-and-student artwork and the
/// Parent / Student switcher. Folds to a one-line header while the keyboard
/// is up, so the form stays in view on small phones.
class _Hero extends StatelessWidget {
  const _Hero({required this.compact, required this.audience, required this.onAudience});

  final bool compact;
  final _Audience audience;
  final ValueChanged<_Audience> onAudience;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final top = MediaQuery.paddingOf(context).top;
    final duration = Motion.of(context, Motion.normal);
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(compact ? Radii.lg : Radii.hero)),
      child: ColoredBox(
        color: p.inkBand,
        child: OnInkBand(
          child: SizedBox(
            width: double.infinity,
            child: AnimatedSize(
              duration: duration,
              curve: Motion.standard,
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  Spacing.lg,
                  top + (compact ? Spacing.sm : Spacing.lg),
                  Spacing.lg,
                  compact ? Spacing.md : Spacing.lg,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: Spacing.maxContentWidth),
                    child: AnimatedSwitcher(
                      duration: duration,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topCenter,
                        children: [...previous, ?current],
                      ),
                      child: compact
                          ? _CompactHeader(key: const ValueKey('compact'), band: p.inkBand)
                          : _FullHero(
                              key: const ValueKey('full'),
                              band: p.inkBand,
                              audience: audience,
                              onAudience: onAudience,
                            ),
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

class _CompactHeader extends StatelessWidget {
  const _CompactHeader({super.key, required this.band});

  final Color band;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: 'BB Academy',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AcademyLogo(size: 36, glow: false),
          const SizedBox(width: 10),
          Text(
            'BB Academy',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: Fonts.display,
              fontWeight: FontWeight.w700,
              fontSize: 20,
              letterSpacing: -0.3,
              color: p.onInkBand,
            ),
          ),
        ],
      ),
    );
  }
}

class _FullHero extends StatelessWidget {
  const _FullHero({super.key, required this.band, required this.audience, required this.onAudience});

  /// The band colour behind (from the page's own palette), for cut-outs in the artwork.
  final Color band;
  final _Audience audience;
  final ValueChanged<_Audience> onAudience;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final parent = audience == _Audience.parent;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandMark(size: 0.6),
        const SizedBox(height: Spacing.sm),
        ExcludeSemantics(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: parent ? 0 : 1),
            duration: Motion.of(context, Motion.slow),
            curve: Motion.standard,
            builder: (context, focus, _) => CustomPaint(
              size: const Size(240, 124),
              painter: _FamilyArtPainter(
                focus: focus,
                ink: p.onInkBand,
                accent: p.highlighter,
                band: band,
              ),
            ),
          ),
        ),
        const SizedBox(height: Spacing.md),
        _AudienceSwitch(value: audience, onChanged: onAudience, band: band),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: AnimatedSwitcher(
            duration: Motion.of(context, Motion.normal),
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, ?current],
            ),
            child: Text(
              parent ? l.loginTagline : l.loginStudentTagline,
              key: ValueKey(audience),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: Fonts.body,
                fontSize: 14,
                height: 1.45,
                color: p.onInkBand.withValues(alpha: 0.74),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Parent / Student segmented switch on the ink band.
class _AudienceSwitch extends StatelessWidget {
  const _AudienceSwitch({required this.value, required this.onChanged, required this.band});

  final _Audience value;
  final ValueChanged<_Audience> onChanged;
  final Color band;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final duration = Motion.of(context, Motion.normal);
    return Semantics(
      container: true,
      label: l.loginAudienceLabel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Container(
          height: Spacing.minTouch,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: p.onInkBand.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(Radii.pill),
            border: Border.all(color: p.onInkBand.withValues(alpha: 0.14)),
          ),
          child: Stack(
            children: [
              AnimatedAlign(
                duration: duration,
                curve: Motion.spring,
                alignment: value == _Audience.parent ? Alignment.centerLeft : Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: p.onInkBand,
                      borderRadius: BorderRadius.circular(Radii.pill),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final (a, icon, label) in [
                    (_Audience.parent, Icons.family_restroom_rounded, l.loginAsParent),
                    (_Audience.student, Icons.school_rounded, l.loginAsStudent),
                  ])
                    Expanded(
                      child: _Segment(
                        selected: value == a,
                        icon: icon,
                        label: label,
                        band: band,
                        onTap: () {
                          if (value == a) return;
                          HapticFeedback.selectionClick();
                          onChanged(a);
                        },
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.selected,
    required this.icon,
    required this.label,
    required this.band,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final Color band;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = selected ? band : p.onInkBand.withValues(alpha: 0.82);
    final duration = Motion.of(context, Motion.normal);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      excludeSemantics: true,
      label: label,
      child: PressScale(
        scale: 0.95,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(Radii.pill),
            focusColor: p.highlighter.withValues(alpha: 0.24),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: color),
                    duration: duration,
                    builder: (context, c, _) => Icon(icon, size: 18, color: c),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: AnimatedDefaultTextStyle(
                      duration: duration,
                      style: TextStyle(
                        fontFamily: Fonts.body,
                        fontSize: 14,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: color,
                      ),
                      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A parent with an arm round their child, the child in a mortarboard with
/// an open book and a school bag, under the logo's rings. Drawn, not an
/// asset, so it follows the theme. [focus] moves from the parent (0) to the
/// student (1): the figure not in focus steps back.
class _FamilyArtPainter extends CustomPainter {
  const _FamilyArtPainter({required this.focus, required this.ink, required this.accent, required this.band});

  final double focus;

  /// Figures.
  final Color ink;

  /// Book and mortarboard (the logo's yellow).
  final Color accent;

  /// The band behind, for lines cut into the figures.
  final Color band;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final u = size.height / 124;
    final cx = size.width / 2;
    final ground = 116 * u;

    // The logo's rings, faint.
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * u;
    for (final (r, a) in [(104.0, 0.05), (80.0, 0.08), (56.0, 0.11)]) {
      ring.color = ink.withValues(alpha: a);
      canvas.drawCircle(Offset(cx, ground - 36 * u), r * u, ring);
    }

    // Ground line.
    canvas.drawRRect(
      RRect.fromLTRBR(cx - 92 * u, ground, cx + 92 * u, ground + 3 * u, Radius.circular(2 * u)),
      Paint()..color = ink.withValues(alpha: 0.18),
    );

    final parentAlpha = 1 - 0.48 * focus;
    final studentAlpha = 0.52 + 0.48 * focus;
    final solid = Paint()..color = ink;
    final px = cx - 32 * u;
    final sx = cx + 30 * u;

    // Student first, so the parent's arm lies over the shoulder.
    _layer(canvas, size, studentAlpha, () {
      // School bag behind the back.
      canvas.drawRRect(
        RRect.fromLTRBR(sx + 8 * u, 78 * u, sx + 22 * u, 104 * u, Radius.circular(5 * u)),
        Paint()..color = ink.withValues(alpha: 0.7),
      );
      canvas.drawPath(_body(sx, 74 * u, 16 * u, 13 * u, ground, 8 * u), solid);
      canvas.drawCircle(Offset(sx, 60 * u), 11 * u, solid);
    });

    _layer(canvas, size, parentAlpha, () {
      canvas.drawPath(_body(px, 50 * u, 22 * u, 18 * u, ground, 10 * u), solid);
      canvas.drawCircle(Offset(px, 33 * u), 13 * u, solid);
      // Arm round the child's shoulder.
      final arm = Path()
        ..moveTo(px + 18 * u, 58 * u)
        ..quadraticBezierTo(px + 36 * u, 62 * u, sx - 12 * u, 79 * u);
      canvas.drawPath(
        arm,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7 * u
          ..strokeCap = StrokeCap.round,
      );
    });

    // Mortarboard on the child, tassel to the side.
    final cap = Paint()..color = accent;
    final capTop = 50 * u;
    canvas.drawPath(
      Path()
        ..moveTo(sx - 15 * u, capTop)
        ..lineTo(sx, capTop - 6 * u)
        ..lineTo(sx + 15 * u, capTop)
        ..lineTo(sx, capTop + 6 * u)
        ..close(),
      cap,
    );
    canvas.drawPath(
      Path()
        ..moveTo(sx, capTop)
        ..lineTo(sx + 12 * u, capTop + 2 * u)
        ..lineTo(sx + 12 * u, capTop + 11 * u),
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 * u
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset(sx + 12 * u, capTop + 12 * u), 2 * u, cap);

    // Open book held at the chest.
    final bx = sx - 2 * u;
    final by = 92 * u;
    final w = 13 * u;
    canvas.drawPath(
      Path()
        ..moveTo(bx - w, by - 5 * u)
        ..quadraticBezierTo(bx - w / 2, by - 8 * u, bx, by - 4 * u)
        ..lineTo(bx, by + 7 * u)
        ..quadraticBezierTo(bx - w / 2, by + 3 * u, bx - w, by + 6 * u)
        ..close()
        ..moveTo(bx + w, by - 5 * u)
        ..quadraticBezierTo(bx + w / 2, by - 8 * u, bx, by - 4 * u)
        ..lineTo(bx, by + 7 * u)
        ..quadraticBezierTo(bx + w / 2, by + 3 * u, bx + w, by + 6 * u)
        ..close(),
      cap,
    );
    final lines = Paint()
      ..color = band.withValues(alpha: 0.55)
      ..strokeWidth = 1 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(bx, by - 4 * u), Offset(bx, by + 7 * u), lines..strokeWidth = 1.4 * u);
    lines.strokeWidth = 0.9 * u;
    for (var i = 0; i < 2; i++) {
      final y = by - 1 * u + i * 3.5 * u;
      canvas.drawLine(Offset(bx - w + 3 * u, y), Offset(bx - 3 * u, y + 0.5 * u), lines);
      canvas.drawLine(Offset(bx + 3 * u, y + 0.5 * u), Offset(bx + w - 3 * u, y), lines);
    }

    // Two sparkles.
    _sparkle(canvas, Offset(cx + 80 * u, 26 * u), 6 * u, accent.withValues(alpha: 0.85));
    _sparkle(canvas, Offset(cx - 84 * u, 46 * u), 4 * u, ink.withValues(alpha: 0.5));

    canvas.restore();
  }

  /// Draws [draw] as one layer at [alpha], so overlapping shapes don't double up.
  static void _layer(Canvas canvas, Size size, double alpha, VoidCallback draw) {
    canvas.saveLayer(Offset.zero & size, Paint()..color = Color.fromRGBO(0, 0, 0, alpha));
    draw();
    canvas.restore();
  }

  /// A torso: rounded shoulders [shoulder] either side of [x] at [top],
  /// narrowing to [hem] at [bottom].
  static Path _body(double x, double top, double shoulder, double hem, double bottom, double r) => Path()
    ..moveTo(x - shoulder, top + r)
    ..quadraticBezierTo(x - shoulder, top, x - shoulder + r, top)
    ..lineTo(x + shoulder - r, top)
    ..quadraticBezierTo(x + shoulder, top, x + shoulder, top + r)
    ..lineTo(x + hem, bottom)
    ..lineTo(x - hem, bottom)
    ..close();

  static void _sparkle(Canvas canvas, Offset c, double r, Color color) {
    final k = r * 0.28;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy - r)
        ..quadraticBezierTo(c.dx + k, c.dy - k, c.dx + r, c.dy)
        ..quadraticBezierTo(c.dx + k, c.dy + k, c.dx, c.dy + r)
        ..quadraticBezierTo(c.dx - k, c.dy + k, c.dx - r, c.dy)
        ..quadraticBezierTo(c.dx - k, c.dy - k, c.dx, c.dy - r)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_FamilyArtPainter old) =>
      old.focus != focus || old.ink != ink || old.accent != accent || old.band != band;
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
