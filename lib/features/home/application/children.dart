import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/endpoints.dart';
import '../../../core/data/cached.dart';
import '../../../core/data/child.dart';
import '../../../core/data/providers.dart';
import '../../../core/storage/cache_store.dart';
import '../../../core/utils/json.dart';
import '../../auth/application/session.dart';
import '../data/dashboard_models.dart';

final childrenProvider =
    AsyncNotifierProvider<ChildrenNotifier, Cached<ChildrenData>>(ChildrenNotifier.new);

class ChildrenNotifier extends CachedNotifier<ChildrenData> {
  @override
  String get cacheKey => CacheStore.key(Endpoints.children);

  @override
  Future<JsonMap> fetch() => ref.read(apiClientProvider).get(Endpoints.children);

  @override
  ChildrenData parse(J json) => ChildrenData.fromJson(json);
}

/// The chosen child's id, kept across launches.
final selectedChildIdProvider = NotifierProvider<SelectedChildId, String?>(SelectedChildId.new);

class SelectedChildId extends Notifier<String?> {
  @override
  String? build() {
    // Re-read after sign-in, which writes the first child to prefs.
    ref.watch(sessionProvider.select((s) => s.signedIn));
    return ref.read(appPrefsProvider).selectedChild;
  }

  Future<void> select(String id) async {
    state = id;
    await ref.read(appPrefsProvider).setSelectedChild(id);
  }
}

/// All children on this number (empty until loaded).
final childListProvider = Provider<List<Child>>(
  (ref) => ref.watch(childrenProvider).value?.data.children ?? const [],
);

/// The selected child, falling back to the first when the saved one is gone.
final selectedChildProvider = Provider<Child?>((ref) {
  final list = ref.watch(childListProvider);
  if (list.isEmpty) return null;
  final id = ref.watch(selectedChildIdProvider);
  for (final c in list) {
    if (c.id == id) return c;
  }
  return list.first;
});

/// Greeting name: from the children call, else what login returned.
final parentNameProvider = Provider<String?>((ref) {
  final fromApi = ref.watch(childrenProvider).value?.data.parentName;
  return fromApi ?? ref.read(appPrefsProvider).parentName;
});
