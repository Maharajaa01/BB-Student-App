import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/data/child.dart';
import '../../../core/location/location_service.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
import '../../../design/animations/entrance.dart';
import '../../../design/components/press_scale.dart';
import '../../../design/components/progress_ring.dart';
import '../../../design/components/surfaces.dart';
import '../../home/application/children.dart';
import '../../home/application/dashboard.dart';
import '../../reached_home/presentation/confirm_flow.dart';
import '../application/home_location_providers.dart';
import '../data/home_location_models.dart';

class HomeLocationScreen extends ConsumerWidget {
  const HomeLocationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final child = ref.watch(selectedChildProvider);
    if (child == null) return Scaffold(appBar: AppBar(title: Text(l.homeLocation)));
    final value = ref.watch(homeLocationProvider(child.id));
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(title: Text(l.homeLocationFor(child.firstName))),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Spacing.maxContentWidth),
          child: switch (value) {
            AsyncValue(value: final cached?) => _Editor(key: ValueKey(child.id), child: child, data: cached.data),
            AsyncValue(hasError: true) => Center(
              child: ErrorState(
                error: value.error,
                onRetry: () => ref.read(homeLocationProvider(child.id).notifier).refresh(),
              ),
            ),
            _ => const Padding(
              padding: EdgeInsets.all(Spacing.screen),
              child: ShimmerLoader(blocks: [320, 80]),
            ),
          },
        ),
      ),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({super.key, required this.child, required this.data});

  final Child child;
  final HomeLocationData data;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  /// The best GPS reading at the house so far, not saved yet.
  LatLngValue? _reading;
  double? _accuracy;
  bool _locating = false;

  /// Taking a few more readings after the first, keeping the most accurate.
  bool _settling = false;
  bool _saving = false;
  String? _error;
  late Set<String> _alsoFor;

  /// Extra readings taken while the fix settles.
  static const _settleReadings = 3;

  @override
  void initState() {
    super.initState();
    // Siblings with no home yet are ticked by default.
    _alsoFor = {
      for (final s in widget.data.siblings)
        if (s.homeSet != true) s.id,
    };
  }

  bool get _accurate => _accuracy == null || _accuracy! <= widget.data.maxAccuracyM;

  /// A fix this good stops the settling early: well inside the server's limit.
  double get _settledAt => widget.data.maxAccuracyM / 2;

  Future<void> _useCurrentLocation() async {
    final l = context.l10n;
    final location = ref.read(locationServiceProvider);
    if (await location.canAsk()) {
      if (!mounted) return;
      final go = await showModalBottomSheet<bool>(
        context: context,
        builder: (ctx) {
          final p = ctx.palette;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: IconBadge(icon: Icons.my_location_rounded, hue: p.blue, size: 56),
                  ),
                  const SizedBox(height: Spacing.md),
                  Text(l.locationExplainerTitle, style: ctx.text.titleLarge, textAlign: TextAlign.center),
                  const SizedBox(height: Spacing.sm),
                  Text(l.locationExplainerHome, style: ctx.text.bodyLarge, textAlign: TextAlign.center),
                  const SizedBox(height: Spacing.lg),
                  FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.continueLabel)),
                  TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.notNow)),
                ],
              ),
            ),
          );
        },
      );
      if (go != true) return;
    }
    setState(() {
      _locating = true;
      _error = null;
    });
    final result = await location.current(timeout: const Duration(seconds: 12));
    if (!mounted) return;
    setState(() => _locating = false);
    if (result.ok) {
      final p = result.position!;
      setState(() {
        _reading = LatLngValue(p.latitude, p.longitude);
        _accuracy = p.accuracy;
      });
      await _settle(location);
      return;
    }
    final failure = result.failure!;
    final message = switch (failure) {
      LocationFailure.serviceOff => l.locationServiceOff,
      LocationFailure.denied || LocationFailure.deniedForever => l.locationDeniedDrag,
      _ => l.locationTimeout,
    };
    context.showSnack(message);
    if (failure == LocationFailure.deniedForever) await location.openAppSettings();
    if (failure == LocationFailure.serviceOff) await location.openLocationSettings();
  }

  /// GPS sharpens over the first seconds: take a few more readings, without
  /// asking again, and keep the most accurate. The ring follows each one.
  Future<void> _settle(LocationService location) async {
    if ((_accuracy ?? 0) <= _settledAt) return;
    setState(() => _settling = true);
    for (var i = 0; i < _settleReadings; i++) {
      final result = await location.current(timeout: const Duration(seconds: 6), request: false);
      if (!mounted) return;
      if (!result.ok) break;
      final pos = result.position!;
      if (_accuracy == null || pos.accuracy < _accuracy!) {
        setState(() {
          _reading = LatLngValue(pos.latitude, pos.longitude);
          _accuracy = pos.accuracy;
        });
      }
      if (_accuracy! <= _settledAt) break;
    }
    if (mounted) setState(() => _settling = false);
  }

  Future<void> _save() async {
    final reading = _reading;
    if (reading == null) return;
    final l = context.l10n;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await ref
          .read(homeLocationRepositoryProvider)
          .save(
            student: widget.child.id,
            latitude: reading.latitude,
            longitude: reading.longitude,
            accuracy: _accuracy,
            alsoFor: _alsoFor.toList(),
          );
      for (final id in {widget.child.id, ...updated}) {
        ref.read(dashboardProvider(id).notifier).refresh().ignore();
      }
      ref.invalidate(homeLocationProvider(widget.child.id));
      if (!mounted) return;
      context.showSnack(l.homeSaved);
      Navigator.of(context).maybePop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = context.errorText(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final d = widget.data;
    final reading = _reading;
    final busy = _locating || _settling;
    final normal = Motion.of(context, Motion.normal);

    return ListView(
      padding: const EdgeInsets.all(Spacing.screen),
      children: [
        Entrance(
          child: _PinArt(searching: busy, pinned: reading != null || d.home != null),
        ),
        const SizedBox(height: Spacing.md),
        Entrance(
          index: 1,
          child: _PointCard(
            icon: Icons.home_rounded,
            hue: p.blue,
            title: l.savedHome,
            point: d.home,
            empty: l.homeNotSetYet,
            address: d.addressLine,
          ),
        ),
        const SizedBox(height: Spacing.md),
        Entrance(index: 2, child: Text(l.placePinHint, style: context.text.bodyMedium)),
        const SizedBox(height: Spacing.md),
        // A minimum, not a fixed height: Tamil at large text needs more.
        Entrance(
          index: 3,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: PressScale(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: p.primary,
                  foregroundColor: p.onPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card)),
                ),
                onPressed: busy || _saving ? null : _useCurrentLocation,
                icon: AnimatedSwitcher(
                  duration: Motion.of(context, Motion.fast),
                  child: busy
                      ? SizedBox.square(
                          key: const ValueKey('busy'),
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: p.textSecondary),
                        )
                      : const Icon(Icons.my_location_rounded, key: ValueKey('idle')),
                ),
                label: Text(l.useMyLocation),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: normal,
          curve: Motion.standard,
          alignment: Alignment.topCenter,
          child: reading == null
              ? const SizedBox(width: double.infinity)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: Spacing.md),
                    _PointCard(
                      icon: Icons.gps_fixed_rounded,
                      hue: _accurate ? p.green : p.orange,
                      title: l.newHomeReading,
                      point: reading,
                    ),
                    const SizedBox(height: Spacing.sm),
                    _AccuracyPanel(
                      accuracy: _accuracy,
                      maxAccuracy: d.maxAccuracyM,
                      accurate: _accurate,
                      settling: _settling,
                    ),
                    for (final s in d.siblings)
                      CheckboxListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        value: _alsoFor.contains(s.id),
                        onChanged: (v) => setState(() => v == true ? _alsoFor.add(s.id) : _alsoFor.remove(s.id)),
                        title: Text(l.alsoUseFor(s.firstName)),
                      ),
                  ],
                ),
        ),
        AnimatedSwitcher(
          duration: normal,
          child: _error == null
              ? const SizedBox(width: double.infinity, key: ValueKey('no-error'))
              : Padding(
                  key: ValueKey(_error),
                  padding: const EdgeInsets.only(top: Spacing.sm),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(_error!, style: context.text.bodyMedium?.copyWith(color: p.ink(p.red))),
                  ),
                ),
        ),
        const SizedBox(height: Spacing.md),
        Entrance(
          index: 4,
          child: PressScale(
            child: FilledButton(
              onPressed: _saving || reading == null || !_accurate ? null : _save,
              child: AnimatedSwitcher(
                duration: Motion.of(context, Motion.fast),
                child: _saving
                    ? SizedBox.square(
                        key: const ValueKey('saving'),
                        dimension: 22,
                        child: CircularProgressIndicator.adaptive(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation(p.textSecondary),
                        ),
                      )
                    : Text(l.saveHome, key: const ValueKey('save')),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// How sure the phone is of where it is: a ring that fills as the fix
/// tightens, the metres inside, and a line saying what that means.
class _AccuracyPanel extends StatelessWidget {
  const _AccuracyPanel({
    required this.accuracy,
    required this.maxAccuracy,
    required this.accurate,
    required this.settling,
  });

  final double? accuracy;
  final double maxAccuracy;
  final bool accurate;
  final bool settling;

  /// 1 at a few metres, falling to empty well past the server's limit.
  double get _quality {
    final a = accuracy;
    if (a == null) return 0;
    return (1 - (a - 5) / (maxAccuracy * 1.5)).clamp(0.05, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final hue = accurate ? p.green : p.orange;
    final metres = (accuracy ?? 0).round();
    final message = settling ? l.gpsSettling : (accurate ? l.accuracyMetres(metres) : l.locationNotAccurate);
    return AnimatedContainer(
      duration: Motion.of(context, Motion.normal),
      curve: Motion.standard,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: p.tint(hue), borderRadius: BorderRadius.circular(Radii.card)),
      child: Row(
        children: [
          Semantics(
            label: '${l.gpsAccuracyLabel}: ${l.accuracyMetres(metres)}',
            excludeSemantics: true,
            child: ProgressRing(
              value: _quality,
              size: 52,
              stroke: 5,
              color: hue,
              trackColor: p.surface,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    '$metres m',
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: Fonts.display,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: p.ink(hue),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedSwitcher(
              duration: Motion.of(context, Motion.normal),
              layoutBuilder: (current, previous) =>
                  Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
              child: Semantics(
                key: ValueKey(message),
                liveRegion: true,
                child: Text(message, style: context.text.bodySmall?.copyWith(color: p.ink(hue))),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A street map in miniature with the house and a location pin. While the
/// phone is [searching], rings pulse out from the pin; once [pinned], the pin
/// stands on the house. Drawn, not an asset, so it follows the theme.
class _PinArt extends StatefulWidget {
  const _PinArt({required this.searching, required this.pinned});

  final bool searching;
  final bool pinned;

  @override
  State<_PinArt> createState() => _PinArtState();
}

class _PinArtState extends State<_PinArt> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_PinArt old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final run = widget.searching && Motion.enabled(context);
    if (run && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!run && _pulse.isAnimating) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ExcludeSemantics(
      child: AppSurface(
        padding: EdgeInsets.zero,
        radius: Radii.card,
        color: p.surfaceSunken,
        child: SizedBox(
          height: 150,
          width: double.infinity,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: widget.pinned ? 1 : 0),
            duration: Motion.of(context, Motion.slow),
            curve: Motion.spring,
            builder: (context, drop, _) => AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) => CustomPaint(
                painter: _PinPainter(
                  pulse: widget.searching ? _pulse.value : null,
                  drop: drop,
                  road: p.surface,
                  block: p.hairline,
                  house: p.textSecondary,
                  pin: p.blue,
                  onPin: p.surface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PinPainter extends CustomPainter {
  const _PinPainter({
    required this.pulse,
    required this.drop,
    required this.road,
    required this.block,
    required this.house,
    required this.pin,
    required this.onPin,
  });

  /// 0–1 through one pulse, or null when not searching.
  final double? pulse;

  /// 0 hovering above the house, 1 standing on it.
  final double drop;
  final Color road;
  final Color block;
  final Color house;
  final Color pin;
  final Color onPin;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final c = Offset(w / 2, h * 0.62);

    // Streets: two crossing roads and a curved lane over the blocks.
    final roadPaint = Paint()
      ..color = road
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, h * 0.78), Offset(w, h * 0.7), roadPaint..strokeWidth = 14);
    canvas.drawLine(Offset(w * 0.3, 0), Offset(w * 0.36, h), roadPaint..strokeWidth = 10);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.62, 0)
        ..quadraticBezierTo(w * 0.7, h * 0.45, w, h * 0.42),
      roadPaint..strokeWidth = 8,
    );
    final blockPaint = Paint()..color = block;
    for (final r in [
      Rect.fromLTWH(w * 0.06, h * 0.14, w * 0.16, h * 0.3),
      Rect.fromLTWH(w * 0.78, h * 0.08, w * 0.14, h * 0.22),
      Rect.fromLTWH(w * 0.08, h * 0.86, w * 0.18, h * 0.2),
      Rect.fromLTWH(w * 0.74, h * 0.8, w * 0.2, h * 0.24),
    ]) {
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(6)), blockPaint);
    }

    // Pulse rings from the house while the phone looks for a fix.
    final t = pulse;
    if (t != null) {
      for (final offset in [0.0, 0.5]) {
        final k = (t + offset) % 1;
        canvas.drawCircle(
          c,
          12 + 52 * k,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = pin.withValues(alpha: 0.5 * (1 - k)),
        );
      }
    }

    // The house.
    const hw = 26.0;
    final body = Rect.fromCenter(center: c + const Offset(0, 6), width: hw, height: 18);
    final housePaint = Paint()..color = house;
    canvas.drawRRect(RRect.fromRectAndRadius(body, const Radius.circular(2)), housePaint);
    canvas.drawPath(
      Path()
        ..moveTo(body.left - 5, body.top + 1)
        ..lineTo(c.dx, body.top - 13)
        ..lineTo(body.right + 5, body.top + 1)
        ..close(),
      housePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(c.dx, body.bottom - 5), width: 7, height: 10),
        const Radius.circular(1.5),
      ),
      Paint()..color = road,
    );

    // Shadow under the pin grows as it lands.
    final tip = Offset(c.dx, body.top - 16 - (1 - drop) * 22);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(c.dx, body.top - 14), width: 8 + 10 * drop, height: 3 + 2 * drop),
      Paint()..color = pin.withValues(alpha: 0.2 + 0.2 * drop),
    );

    // The pin: a round head tapering to the tip, with a hole.
    const r = 13.0;
    final head = tip - const Offset(0, 2.2 * r);
    final a = math.asin(0.62);
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(head.dx - r * math.cos(a), head.dy + r * math.sin(a))
        ..arcTo(Rect.fromCircle(center: head, radius: r), math.pi - a, math.pi + 2 * a, false)
        ..close(),
      Paint()..color = pin,
    );
    canvas.drawCircle(head, r * 0.4, Paint()..color = onPin);
  }

  @override
  bool shouldRepaint(_PinPainter old) =>
      old.pulse != pulse ||
      old.drop != drop ||
      old.road != road ||
      old.block != block ||
      old.house != house ||
      old.pin != pin ||
      old.onPin != onPin;
}

/// A labelled latitude / longitude (and address, if known).
class _PointCard extends StatelessWidget {
  const _PointCard({required this.icon, required this.hue, required this.title, this.point, this.empty, this.address});

  final IconData icon;
  final Color hue;
  final String title;
  final LatLngValue? point;
  final String? empty;
  final String? address;

  @override
  Widget build(BuildContext context) {
    final pt = point;
    final p = context.palette;
    final secondary = context.text.bodySmall?.copyWith(color: p.textSecondary);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon: icon, hue: hue, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.labelLarge),
                const SizedBox(height: 4),
                Text(
                  pt == null ? (empty ?? '') : '${pt.latitude.toStringAsFixed(6)}, ${pt.longitude.toStringAsFixed(6)}',
                  style: context.text.bodyMedium,
                ),
                if (address != null && address!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(address!, style: secondary),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
