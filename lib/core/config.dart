/// Build-time configuration, passed with `--dart-define` (see README).
abstract final class AppConfig {
  /// e.g. https://bbacademy.dreamtechsolution.com (no trailing slash).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://bbacademy.dreamtechsolution.com',
  );

  /// `dev` or `prod`; set by the flavor launch configs.
  static const String flavor = String.fromEnvironment('FLAVOR', defaultValue: 'prod');

  /// Public privacy policy page. Ask the academy for the final URL before release.
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: 'https://bbacademy.dreamtechsolution.com/parent-app-privacy',
  );

  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.bbacademy.parent';

  /// Filled in once the App Store listing exists (numeric Apple ID).
  static const String appStoreUrl = String.fromEnvironment(
    'APP_STORE_URL',
    defaultValue: 'https://apps.apple.com/app/id0000000000',
  );

  static const String methodPrefix = '/api/method/bb_tution_management.mobile_api.';

  static bool get isDev => flavor == 'dev';
}
