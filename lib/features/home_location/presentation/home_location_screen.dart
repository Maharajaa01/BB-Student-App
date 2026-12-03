import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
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
        AsyncValue(value: final cached?) => _Editor(
            key: ValueKey(child.id),
            child: child,
            data: cached.data,
          ),
        AsyncValue(hasError: true) => Center(
            child: ErrorState(
              error: value.error,
              onRetry: () => ref.read(homeLocationProvider(child.id).notifier).refresh(),
            ),
          ),
        _ => const Padding(padding: EdgeInsets.all(Spacing.screen), child: ShimmerLoader(blocks: [320, 80])),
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
  /// Fallback centre (Chennai) if neither a pin nor the academy is known.
  static const _chennai = LatLng(13.0827, 80.2707);

  GoogleMapController? _map;
  late LatLng _pin;
  double? _accuracy;
  bool _moved = false;
  bool _locating = false;
  bool _saving = false;
  String? _error;
  late Set<String> _alsoFor;

  @override
  void initState() {
    super.initState();
    final d = widget.data;
    final start = d.home ?? d.tuition;
    _pin = start == null ? _chennai : LatLng(start.latitude, start.longitude);
    // Siblings with no home yet are ticked by default.
    _alsoFor = {for (final s in d.siblings) if (s.homeSet != true) s.id};
    if (!d.isSet) _tryDeviceLocationQuietly();
  }

  @override
  void dispose() {
    _map?.dispose();
    super.dispose();
  }

  /// No pin yet: centre on the phone if permission was already given (no prompt here).
  Future<void> _tryDeviceLocationQuietly() async {
    final location = ref.read(locationServiceProvider);
    if (!await location.hasPermission()) return;
    final result = await location.current(request: false, maxAge: const Duration(minutes: 5));
    if (!mounted || !result.ok || _moved) return;
    _setFromGps(result.position!.latitude, result.position!.longitude, result.position!.accuracy);
  }

  void _setFromGps(double lat, double lng, double accuracy) {
    setState(() {
      _pin = LatLng(lat, lng);
      _accuracy = accuracy;
      _moved = true;
      _error = null;
    });
    _map?.animateCamera(CameraUpdate.newLatLngZoom(_pin, 18));
  }

  void _setManually(LatLng p) {
    setState(() {
      _pin = p;
      _accuracy = null; // A dragged pin is the parent's choice, not a GPS reading.
      _moved = true;
      _error = null;
    });
  }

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
    setState(() => _locating = true);
    final result = await location.current(timeout: const Duration(seconds: 12));
    if (!mounted) return;
    setState(() => _locating = false);
    if (result.ok) {
      _setFromGps(result.position!.latitude, result.position!.longitude, result.position!.accuracy);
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
    final l = context.l10n;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await ref.read(homeLocationRepositoryProvider).save(
            student: widget.child.id,
            latitude: _pin.latitude,
            longitude: _pin.longitude,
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
    final tuition = d.tuition;
    final inaccurate = _accuracy != null && _accuracy! > d.maxAccuracyM;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('home'),
        position: _pin,
        draggable: true,
        onDragEnd: _setManually,
        infoWindow: InfoWindow(title: l.homePin),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
      if (tuition != null)
        Marker(
          markerId: const MarkerId('academy'),
          position: LatLng(tuition.latitude, tuition.longitude),
          infoWindow: const InfoWindow(title: 'BB Academy'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          alpha: 0.85,
        ),
    };

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Semantics(
                label: l.mapSemantics,
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(target: _pin, zoom: d.isSet ? 17.5 : 15),
                  markers: markers,
                  onMapCreated: (c) => _map = c,
                  onTap: _setManually,
                  myLocationEnabled: false,
                  myLocationButtonEnabled: false,
                  mapToolbarEnabled: false,
                  zoomControlsEnabled: false,
                  style: dark ? _darkMapStyle : null,
                ),
              ),
              Positioned(
                right: Spacing.md,
                bottom: Spacing.md,
                child: FloatingActionButton.extended(
                  heroTag: 'locate',
                  backgroundColor: BrandColors.black,
                  foregroundColor: BrandColors.white,
                  onPressed: _locating ? null : _useCurrentLocation,
                  icon: _locating
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: BrandColors.white),
                        )
                      : const Icon(Icons.my_location_rounded),
                  label: Text(l.useMyLocation),
                ),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Spacing.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_moved || d.isSet ? l.dragPinHint : l.placePinHint, style: context.text.bodyMedium),
                if (_accuracy != null) ...[
                  const SizedBox(height: Spacing.sm),
                  Row(
                    children: [
                      Icon(
                        inaccurate ? Icons.warning_amber_rounded : Icons.gps_fixed_rounded,
                        size: 18,
                        color: inaccurate ? BrandColors.warning : BrandColors.success,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          inaccurate ? l.locationNotAccurate : l.accuracyMetres(_accuracy!.round()),
                          style: context.text.bodySmall?.copyWith(
                            color: inaccurate ? BrandColors.warning : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (d.addressLine.isNotEmpty) ...[
                  const SizedBox(height: Spacing.md),
                  AppCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.home_work_outlined, color: context.appColors.textSecondary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.addressOnFile, style: context.text.labelMedium),
                              Text(d.addressLine, style: context.text.bodyMedium),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                for (final s in d.siblings)
                  CheckboxListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _alsoFor.contains(s.id),
                    onChanged: (v) => setState(() => v == true ? _alsoFor.add(s.id) : _alsoFor.remove(s.id)),
                    title: Text(l.alsoUseFor(s.firstName)),
                  ),
                if (_error != null) ...[
                  const SizedBox(height: Spacing.sm),
                  Semantics(
                    liveRegion: true,
                    child: Text(_error!, style: context.text.bodyMedium?.copyWith(color: context.colors.error)),
                  ),
                ],
                const SizedBox(height: Spacing.md),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator.adaptive(strokeWidth: 2.5),
                        )
                      : Text(l.saveHome),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

const _darkMapStyle = '''
[{"elementType":"geometry","stylers":[{"color":"#1d1d1d"}]},
{"elementType":"labels.text.fill","stylers":[{"color":"#9a9a9a"}]},
{"elementType":"labels.text.stroke","stylers":[{"color":"#1d1d1d"}]},
{"featureType":"road","elementType":"geometry","stylers":[{"color":"#2c2c2c"}]},
{"featureType":"water","elementType":"geometry","stylers":[{"color":"#0e1626"}]}]
''';
