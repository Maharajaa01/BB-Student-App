import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/endpoints.dart';
import '../../../core/data/cached.dart';
import '../../../core/data/providers.dart';
import '../../../core/storage/cache_store.dart';
import '../../../core/utils/json.dart';
import '../../reached_home/application/reminders.dart';
import '../data/dashboard_models.dart';

final dashboardProvider =
    AsyncNotifierProvider.family<DashboardNotifier, Cached<Dashboard>, String>(DashboardNotifier.new);

class DashboardNotifier extends CachedNotifier<Dashboard> {
  DashboardNotifier(this.student);

  final String student;

  @override
  String get cacheKey => CacheStore.key(Endpoints.dashboard, student);

  @override
  Future<JsonMap> fetch() =>
      ref.read(apiClientProvider).get(Endpoints.dashboard, query: {'student': student});

  @override
  Dashboard parse(J json) => Dashboard.fromJson(json);

  @override
  void onFresh(Dashboard data) {
    final rh = data.reachedHome;
    if (rh != null) {
      ref.read(reminderSchedulerProvider).sync(
            student: student,
            childName: data.student?.name,
            state: rh,
          );
    }
  }

  /// After a confirm: swap in the new Reached Home state without a full reload.
  Future<void> applyReachedHome(JsonMap reachedHome) async {
    final saved = ref.read(cacheStoreProvider).read(cacheKey);
    final json = <String, dynamic>{...?saved?.json, 'reached_home': reachedHome};
    await replace(json);
  }
}
