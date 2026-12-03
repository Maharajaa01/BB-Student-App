import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/endpoints.dart';
import '../../../core/data/providers.dart';
import '../../../core/storage/cache_store.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/version.dart';
import '../data/auth_models.dart';
import '../data/auth_repository.dart';

/// The splash config. Falls back to the last saved copy when offline, so a
/// parent with no signal can still open the app and see saved data.
final appConfigProvider = FutureProvider<AppConfigData>((ref) async {
  final cache = ref.read(cacheStoreProvider);
  final key = CacheStore.key(Endpoints.appConfig);
  try {
    final config = await ref.read(authRepositoryProvider).getConfig();
    await cache.write(key, {
      'min_version': config.minVersion,
      'latest_version': config.latestVersion,
      'support_mobile': config.supportMobile,
      'academy_name': config.academyName,
      'login_mode': config.loginMode,
      'forgot_password': config.forgotPassword,
      'otp_length': config.otpLength,
      'resend_after': config.resendAfter,
      // Maintenance is never cached: an old flag must not lock the app.
    });
    return config;
  } catch (_) {
    final saved = cache.read(key);
    if (saved != null) return AppConfigData.fromJson(J.of(saved.json));
    rethrow;
  }
});

final updateStatusProvider = Provider<UpdateStatus>((ref) {
  final config = ref.watch(appConfigProvider).value;
  if (config == null) return UpdateStatus.none;
  return updateStatusFor(
    current: ref.watch(packageInfoProvider).version,
    minVersion: config.minVersion,
    latestVersion: config.latestVersion,
  );
});
