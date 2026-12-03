import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/data/child.dart';
import '../../../core/data/providers.dart';
import '../../../core/location/location_service.dart';
import '../../../core/widgets/context_ext.dart';
import '../../home/application/children.dart';
import '../../home/application/dashboard.dart';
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

/// Tap on "Reached Home": optional location, then confirm (with retries).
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
      final location = ref.read(locationServiceProvider);
      final required = state.locationMode == LocationMode.required;
      var ask = true;
      if (await location.canAsk()) {
        if (!context.mounted) return;
        ask = await _explainLocation(context, required: required);
        if (!ask && required) return;
      }
      if (ask) {
        final result = await location.current(maxAge: const Duration(minutes: 2));
        if (result.ok) {
          lat = result.position!.latitude;
          lng = result.position!.longitude;
        } else if (required) {
          if (context.mounted) await _locationNeeded(context, ref, result.failure!);
          return;
        }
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

Future<bool> _explainLocation(BuildContext context, {required bool required}) async {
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
              child: Text(required ? l.cancel : l.confirmWithoutLocation),
            ),
          ],
        ),
      ),
    ),
  );
  // Dismissing the sheet in record mode still confirms, without location.
  return result ?? false;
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
