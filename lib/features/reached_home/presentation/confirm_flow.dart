import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/data/child.dart';
import '../../../core/data/providers.dart';
import '../../../core/location/location_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/context_ext.dart';
import '../../home/application/children.dart';
import '../../home/application/dashboard.dart';
import '../../home_location/application/home_location_providers.dart';
import '../data/reached_home_models.dart';
import '../data/reached_home_repository.dart';

final locationServiceProvider = Provider<LocationService>((ref) => const LocationService());

/// Students whose confirm call is running (the button is disabled meanwhile).
final confirmingProvider = NotifierProvider<Confirming, Set<String>>(Confirming.new);

class Confirming extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  bool start(String id) {
    if (state.contains(id)) return false;
    state = {...state, id};
    return true;
  }

  void done(String id) => state = {...state}..remove(id);
}

/// Phone within this distance of the student's saved home counts as at home.
/// Same value as AT_HOME_RADIUS_M on the server (reached_home.py).
const atHomeRadiusM = 200.0;

/// Tap on "Reached Home": the phone's position is checked against the
/// latitude / longitude saved on the Student, then confirmed (with retries).
Future<void> confirmReachedHome(
  BuildContext context,
  WidgetRef ref, {
  required Child child,
  required ReachedHomeState state,
}) async {
  final busy = ref.read(confirmingProvider.notifier);
  if (!busy.start(child.id)) return;
  final l = context.l10n;
  try {
    double? lat;
    double? lng;

    if (state.locationMode != LocationMode.off) {
      // 1. Where the student lives, as saved on the Student record.
      final home = (await ref.read(homeLocationRepositoryProvider).fetch(child.id)).home;
      if (home == null) {
        if (context.mounted) await _homeNotMapped(context, child);
        return;
      }

      // 2. Where the phone is now.
      final location = ref.read(locationServiceProvider);
      if (await location.canAsk()) {
        if (!context.mounted) return;
        if (!await _explainLocation(context)) return;
      }
      final result = await location.current(maxAge: const Duration(minutes: 2));
      if (!result.ok) {
        if (context.mounted) await _locationNeeded(context, ref, result.failure!);
        return;
      }
      lat = result.position!.latitude;
      lng = result.position!.longitude;

      // 3. Only accept the tap near home.
      final metres = location.distanceBetween(lat, lng, home.latitude, home.longitude);
      if (metres > atHomeRadiusM) {
        if (context.mounted) await _awayFromHome(context, child, metres);
        return;
      }
    }

    final reachedHome = await ref
        .read(reachedHomeRepositoryProvider)
        .confirm(student: child.id, latitude: lat, longitude: lng);

    await ref.read(dashboardProvider(child.id).notifier).applyReachedHome(reachedHome);
    await ref.read(notificationsProvider).cancelReachedHome(child.id, ReachedHomeState.fromJsonMap(reachedHome).dateKey);
    ref.read(childrenProvider.notifier).refresh().ignore();
    if (context.mounted) context.showSnack(l.confirmedSnack(child.firstName));
  } on ApiException catch (e) {
    if (context.mounted) {
      if (e.kind == ApiErrorKind.validation && e.message != null) {
        await showAdaptiveDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog.adaptive(
            title: Text(l.couldNotConfirm),
            content: Text(e.message!),
            actions: [adaptiveAction(context: ctx, onPressed: () => Navigator.of(ctx).pop(), child: Text(l.ok))],
          ),
        );
      } else {
        context.showSnack(context.errorText(e));
      }
    }
    // The state may have moved on (e.g. midnight); reload it.
    ref.read(dashboardProvider(child.id).notifier).refresh().ignore();
  } finally {
    busy.done(child.id);
  }
}

Future<bool> _explainLocation(BuildContext context) async {
  final l = context.l10n;
  final result = await showModalBottomSheet<bool>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.my_location_rounded, size: 40, color: ctx.colors.onSurface),
            const SizedBox(height: Spacing.md),
            Text(l.locationExplainerTitle, style: ctx.text.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: Spacing.sm),
            Text(l.locationExplainerReachedHome, style: ctx.text.bodyLarge, textAlign: TextAlign.center),
            const SizedBox(height: Spacing.lg),
            FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.continueLabel)),
            const SizedBox(height: Spacing.sm),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l.cancel),
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}

Future<void> _homeNotMapped(BuildContext context, Child child) async {
  final l = context.l10n;
  final setNow = await showAdaptiveDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(l.homeNotMappedTitle),
      content: Text(l.homeNotMappedBody(child.firstName)),
      actions: [
        adaptiveAction(context: ctx, onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.cancel)),
        adaptiveAction(context: ctx, onPressed: () => Navigator.of(ctx).pop(true), child: Text(l.setHomeNow)),
      ],
    ),
  );
  if (setNow == true && context.mounted) context.push(Routes.homeLocation).ignore();
}

Future<void> _awayFromHome(BuildContext context, Child child, double metres) async {
  final l = context.l10n;
  await showAdaptiveDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(l.awayFromHomeTitle),
      content: Text(l.awayFromHomeBody(Fmt.distance(metres), child.firstName)),
      actions: [adaptiveAction(context: ctx, onPressed: () => Navigator.of(ctx).pop(), child: Text(l.ok))],
    ),
  );
}

Future<void> _locationNeeded(BuildContext context, WidgetRef ref, LocationFailure failure) async {
  final l = context.l10n;
  final location = ref.read(locationServiceProvider);
  final serviceOff = failure == LocationFailure.serviceOff;
  await showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.location_off_rounded, size: 40, color: ctx.colors.error),
            const SizedBox(height: Spacing.md),
            Text(l.locationNeededTitle, style: ctx.text.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: Spacing.sm),
            Text(
              serviceOff ? l.locationServiceOff : l.locationNeededBody,
              style: ctx.text.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Spacing.lg),
            if (failure != LocationFailure.timeout)
              FilledButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  serviceOff ? location.openLocationSettings() : location.openAppSettings();
                },
                child: Text(l.openSettings),
              ),
            const SizedBox(height: Spacing.sm),
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l.cancel)),
          ],
        ),
      ),
    ),
  );
}
