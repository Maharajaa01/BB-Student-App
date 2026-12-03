import 'package:shared_preferences/shared_preferences.dart';

/// Small, non-secret app settings.
class AppPrefs {
  AppPrefs(this._prefs);

  final SharedPreferences _prefs;

  static const _selectedChild = 'selected_child';
  static const _locale = 'locale';
  static const _notifications = 'notifications_on';
  static const _mustChangePassword = 'must_change_password';
  static const _dismissedUpdate = 'dismissed_update_version';
  static const _askedNotifications = 'asked_notification_permission';
  static const _parentName = 'parent_name';
  static const _themeMode = 'theme_mode';
  static const _role = 'session_role';
  static const _staffName = 'staff_name';
  static const _staffStandard = 'staff_standard';
  static const _staffBatch = 'staff_batch';

  /// Who is signed in: a parent (default) or staff.
  bool get isStaff => _prefs.getString(_role) == 'staff';
  Future<void> setStaff(bool staff) =>
      staff ? _prefs.setString(_role, 'staff') : _prefs.remove(_role);

  String? get staffName => _prefs.getString(_staffName);
  Future<void> setStaffName(String? name) =>
      name == null ? _prefs.remove(_staffName) : _prefs.setString(_staffName, name);

  /// The standard + batch staff last opened, so the board reopens on it.
  String? get staffStandard => _prefs.getString(_staffStandard);
  String? get staffBatch => _prefs.getString(_staffBatch);
  Future<void> setStaffClass(String standard, String batch) async {
    await _prefs.setString(_staffStandard, standard);
    await _prefs.setString(_staffBatch, batch);
  }

  String? get selectedChild => _prefs.getString(_selectedChild);
  Future<void> setSelectedChild(String? id) =>
      id == null ? _prefs.remove(_selectedChild) : _prefs.setString(_selectedChild, id);

  /// 'en' or 'ta'; null follows the phone.
  String? get localeCode => _prefs.getString(_locale);
  Future<void> setLocaleCode(String code) => _prefs.setString(_locale, code);

  bool get notificationsOn => _prefs.getBool(_notifications) ?? true;
  Future<void> setNotificationsOn(bool on) => _prefs.setBool(_notifications, on);

  bool get mustChangePassword => _prefs.getBool(_mustChangePassword) ?? false;
  Future<void> setMustChangePassword(bool value) => _prefs.setBool(_mustChangePassword, value);

  String? get dismissedUpdateVersion => _prefs.getString(_dismissedUpdate);
  Future<void> setDismissedUpdateVersion(String v) => _prefs.setString(_dismissedUpdate, v);

  bool get askedNotificationPermission => _prefs.getBool(_askedNotifications) ?? false;
  Future<void> setAskedNotificationPermission() => _prefs.setBool(_askedNotifications, true);

  /// 'light' or 'dark'; null follows the phone. Belongs to the phone, like the language.
  String? get themeMode => _prefs.getString(_themeMode);
  Future<void> setThemeMode(String? mode) =>
      mode == null ? _prefs.remove(_themeMode) : _prefs.setString(_themeMode, mode);

  String? get parentName => _prefs.getString(_parentName);
  Future<void> setParentName(String? name) =>
      name == null ? _prefs.remove(_parentName) : _prefs.setString(_parentName, name);

  /// Everything tied to the signed-in parent. The language choice and the
  /// "already asked for notifications" flag belong to the phone and stay.
  Future<void> clearSession() async {
    await _prefs.remove(_selectedChild);
    await _prefs.remove(_mustChangePassword);
    await _prefs.remove(_parentName);
    await _prefs.remove(_role);
    await _prefs.remove(_staffName);
    await _prefs.remove(_staffStandard);
    await _prefs.remove(_staffBatch);
  }
}
