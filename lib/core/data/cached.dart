import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/application/session.dart';
import '../api/api_exception.dart';
import '../storage/cache_store.dart';
import '../utils/json.dart';
import 'providers.dart';

/// Data plus where it came from.
class Cached<T> {
  const Cached(this.data, {required this.fetchedAt, this.fromCache = false, this.refreshError});

  final T data;
  final DateTime fetchedAt;

  /// Shown from storage; a network refresh has not succeeded yet.
  final bool fromCache;

  /// The last refresh failed; [data] is the older copy.
  final ApiException? refreshError;

  bool get isStale => fromCache || refreshError != null;

  Cached<T> withError(ApiException? error) =>
      Cached(data, fetchedAt: fetchedAt, fromCache: fromCache, refreshError: error);
}

/// Shows the last saved response at once, then refreshes from the network.
///
/// A failed refresh keeps the saved data on screen (with [Cached.refreshError]
/// set) rather than replacing it with an error, unless the failure means the
/// data must not be shown (signed out / not your child).
abstract class CachedNotifier<T> extends AsyncNotifier<Cached<T>> {
  /// Cache key, e.g. CacheStore.key(endpoint, student, month).
  String get cacheKey;

  Future<JsonMap> fetch();

  T parse(J json);

  /// Called with every fresh network copy (not with the saved one).
  void onFresh(T data) {}

  bool _refreshing = false;

  CacheStore get _cache => ref.read(cacheStoreProvider);

  @override
  Future<Cached<T>> build() async {
    // Rebuilds (and drops old data) whenever the parent signs in or out.
    final signedIn = ref.watch(sessionProvider.select((s) => s.signedIn));
    if (!signedIn) throw const ApiException(ApiErrorKind.unauthorized);
    final saved = _cache.read(cacheKey);
    if (saved != null) {
      T? data;
      try {
        data = parse(J.of(saved.json));
      } catch (_) {
        data = null; // An old cache shape: ignore it.
      }
      if (data != null) {
        // Paint the saved copy now; refresh once it is on screen. (A timer,
        // not a microtask: the saved copy must be the state before refresh runs.)
        Timer.run(() {
          if (ref.mounted) unawaited(refresh());
        });
        return Cached(data, fetchedAt: saved.savedAt, fromCache: true);
      }
    }
    return _load();
  }

  Future<Cached<T>> _load() async {
    final json = await fetch();
    final data = parse(J.of(json));
    await _cache.write(cacheKey, json);
    onFresh(data);
    return Cached(data, fetchedAt: DateTime.now());
  }

  /// Pull-to-refresh. Completes when the network call ends.
  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    final previous = state.value;
    try {
      final fresh = await _load();
      if (ref.mounted) state = AsyncData(fresh);
    } on ApiException catch (e, st) {
      if (!ref.mounted) return;
      if (previous != null && e.isTransient) {
        state = AsyncData(previous.withError(e));
      } else if (previous != null && e.kind == ApiErrorKind.cancelled) {
        // Nothing to report.
      } else {
        state = AsyncError(e, st);
      }
    } catch (e, st) {
      if (ref.mounted) state = AsyncError(e, st);
    } finally {
      _refreshing = false;
    }
  }

  /// Replaces the data after a write (e.g. Reached Home confirm), and saves it.
  Future<void> replace(JsonMap json) async {
    await _cache.write(cacheKey, json);
    final data = parse(J.of(json));
    onFresh(data);
    if (ref.mounted) state = AsyncData(Cached(data, fetchedAt: DateTime.now()));
  }
}

/// A (student, month) pair for per-month screens. `month` null = this month.
typedef StudentMonth = ({String student, String? month});
