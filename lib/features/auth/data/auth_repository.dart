import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/data/providers.dart';
import '../../../core/storage/secure_store.dart';
import '../../../core/utils/json.dart';
import 'auth_models.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(secureStoreProvider),
    appVersion: ref.watch(packageInfoProvider).version,
  ),
);

class AuthRepository {
  AuthRepository(this._api, this._secure, {required this.appVersion});

  final ApiClient _api;
  final SecureStore _secure;
  final String appVersion;

  /// Phase 2: return the FCM token once Firebase is configured.
  Future<String?> pushToken() async => null;

  Future<AppConfigData> getConfig() async =>
      AppConfigData.fromJson(J.of(await _api.get(Endpoints.appConfig)));

  /// [mobile] must already be the 10 normalised digits.
  Future<LoginResult> login({required String mobile, required String password}) async {
    final json = await _api.post(Endpoints.login, body: {
      'mobile': mobile,
      'password': password,
      'device_id': await _secure.deviceId(),
      'device_name': await deviceName(),
      'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      'app_version': appVersion,
      'push_token': await pushToken(),
    });
    final result = LoginResult.tryParse(J.of(json));
    if (result == null) throw const ApiException(ApiErrorKind.unknown);
    return result;
  }

  /// Returns how many other phones were signed out.
  Future<int> changePassword({required String current, required String next}) async {
    final json = await _api.post(Endpoints.changePassword, body: {
      'current_password': current,
      'new_password': next,
    });
    return J.of(json).integer('other_devices_signed_out') ?? 0;
  }

  /// Staff sign in with their desk user id (or email / mobile) and password.
  Future<StaffLoginResult> staffLogin({required String username, required String password}) async {
    final json = await _api.post(Endpoints.staffLogin, body: {
      'username': username.trim(),
      'password': password,
      'device_id': await _secure.deviceId(),
      'device_name': await deviceName(),
      'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      'app_version': appVersion,
    });
    final result = StaffLoginResult.tryParse(J.of(json));
    if (result == null) throw const ApiException(ApiErrorKind.unknown);
    return result;
  }

  Future<void> logout({bool staff = false}) => _api.post(staff ? Endpoints.staffLogout : Endpoints.logout);

  Future<int> logoutAllDevices() async =>
      J.of(await _api.post(Endpoints.logoutAllDevices)).integer('signed_out') ?? 0;

  Future<AccountData> getAccount() async => AccountData.fromJson(J.of(await _api.get(Endpoints.account)));

  Future<void> updateDevice() async {
    await _api.post(Endpoints.updateDevice, body: {
      'app_version': appVersion,
      'device_name': await deviceName(),
      'push_token': await pushToken(),
    });
  }

  static String? _deviceName;

  /// "Samsung SM-A155F" / "iPhone 13".
  static Future<String> deviceName() async {
    if (_deviceName != null) return _deviceName!;
    try {
      final info = DeviceInfoPlugin();
      if (kIsWeb) {
        _deviceName = 'Web browser';
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        final a = await info.androidInfo;
        final brand = a.manufacturer.isEmpty
            ? ''
            : '${a.manufacturer[0].toUpperCase()}${a.manufacturer.substring(1)} ';
        _deviceName = '$brand${a.model}'.trim();
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final i = await info.iosInfo;
        _deviceName = i.utsname.machine.isNotEmpty ? '${i.model} (${i.utsname.machine})' : i.model;
      }
    } catch (_) {}
    return _deviceName ??= kIsWeb ? 'Web browser' : defaultTargetPlatform.name;
  }
}

/// Strips spaces, +91 / 91 / leading 0. Returns the 10 digits, or null.
String? normalizeMobile(String input) {
  var digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 12 && digits.startsWith('91')) digits = digits.substring(2);
  if (digits.length == 11 && digits.startsWith('0')) digits = digits.substring(1);
  return digits.length == 10 ? digits : null;
}
