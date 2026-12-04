import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/colors.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/data/child.dart';
import '../../../core/location/location_service.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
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
      appBar: AppBar(title: Text(l.homeLocationFor(child.firstName))),
      body: switch (value) {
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
  /// The latest GPS reading at the house, not saved yet.
  LatLngValue? _reading;
  double? _accuracy;
  bool _locating = false;
  bool _saving = false;
  String? _error;
  late Set<String> _alsoFor;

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

  Future<void> _useCurrentLocation() async {
    final l = context.l10n;
    final location = ref.read(locationServiceProvider);
    if (await location.canAsk()) {
      if (!mounted) return;
      final go = await showModalBottomSheet<bool>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.my_location_rounded, size: 40),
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
        ),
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
    final d = widget.data;
    final reading = _reading;

    return ListView(
      padding: const EdgeInsets.all(Spacing.screen),
      children: [
        _PointCard(
          icon: Icons.home_rounded,
          title: l.savedHome,
          point: d.home,
          empty: l.homeNotSetYet,
          address: d.addressLine,
        ),
        const SizedBox(height: Spacing.md),
        Text(l.placePinHint, style: context.text.bodyMedium),
        const SizedBox(height: Spacing.md),
        // A minimum, not a fixed height: Tamil at large text needs more.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: BrandColors.black, foregroundColor: BrandColors.white),
            onPressed: _locating || _saving ? null : _useCurrentLocation,
            icon: _locating
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: BrandColors.white),
                  )
                : const Icon(Icons.my_location_rounded),
            label: Text(l.useMyLocation),
          ),
        ),
        if (reading != null) ...[
          const SizedBox(height: Spacing.md),
          _PointCard(icon: Icons.gps_fixed_rounded, title: l.newHomeReading, point: reading),
          const SizedBox(height: Spacing.sm),
          Row(
            children: [
              Icon(
                _accurate ? Icons.gps_fixed_rounded : Icons.warning_amber_rounded,
                size: 18,
                color: _accurate ? BrandColors.success : BrandColors.warning,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _accurate ? l.accuracyMetres((_accuracy ?? 0).round()) : l.locationNotAccurate,
                  style: context.text.bodySmall?.copyWith(color: _accurate ? null : BrandColors.warning),
                ),
              ),
            ],
          ),
          for (final s in d.siblings)
            CheckboxListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _alsoFor.contains(s.id),
              onChanged: (v) => setState(() => v == true ? _alsoFor.add(s.id) : _alsoFor.remove(s.id)),
              title: Text(l.alsoUseFor(s.firstName)),
            ),
        ],
        if (_error != null) ...[
          const SizedBox(height: Spacing.sm),
          Semantics(
            liveRegion: true,
            child: Text(_error!, style: context.text.bodyMedium?.copyWith(color: context.colors.error)),
          ),
        ],
        const SizedBox(height: Spacing.md),
        FilledButton(
          onPressed: _saving || reading == null || !_accurate ? null : _save,
          child: _saving
              ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator.adaptive(strokeWidth: 2.5))
              : Text(l.saveHome),
        ),
      ],
    );
  }
}

/// A labelled latitude / longitude (and address, if known).
class _PointCard extends StatelessWidget {
  const _PointCard({required this.icon, required this.title, this.point, this.empty, this.address});

  final IconData icon;
  final String title;
  final LatLngValue? point;
  final String? empty;
  final String? address;

  @override
  Widget build(BuildContext context) {
    final p = point;
    final secondary = context.text.bodySmall?.copyWith(color: context.appColors.textSecondary);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: context.appColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.labelLarge),
                const SizedBox(height: 4),
                Text(
                  p == null ? (empty ?? '') : '${p.latitude.toStringAsFixed(6)}, ${p.longitude.toStringAsFixed(6)}',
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
