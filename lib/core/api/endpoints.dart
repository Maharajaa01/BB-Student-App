/// Method paths, relative to `/api/method/bb_tution_management.mobile_api.`.
abstract final class Endpoints {
  // auth.py
  static const appConfig = 'auth.get_app_config';
  static const login = 'auth.login';
  static const changePassword = 'auth.change_password';
  static const logout = 'auth.logout';

  // home.py
  static const children = 'home.get_children';
  static const dashboard = 'home.get_dashboard';

  // reached_home.py
  static const reachedHomeStatus = 'reached_home.get_status';
  static const reachedHomeConfirm = 'reached_home.confirm';
  static const reachedHomeHistory = 'reached_home.get_history';

  // home_location.py
  static const homeLocation = 'home_location.get_home_location';
  static const setHomeLocation = 'home_location.set_home_location';

  // profile.py
  static const profile = 'profile.get_profile';

  // academics
  static const attendance = 'attendance.get_attendance';
  static const performance = 'performance.get_performance';
  static const tests = 'class_tests.get_tests';
  static const test = 'class_tests.get_test';
  static const behaviour = 'behaviour.get_behaviour';
  static const discipline = 'discipline.get_discipline';

  // fees.py
  static const fees = 'fees.get_fees';
  static const receipts = 'fees.get_receipts';

  // account.py
  static const account = 'account.get_account';
  static const updateDevice = 'account.update_device';
  static const logoutAllDevices = 'account.logout_all_devices';

  // staff.py (staff sign in with their desk password; token in X-Staff-Token)
  static const staffLogin = 'staff.login';
  static const staffLogout = 'staff.logout';
  static const staffOptions = 'staff.get_options';
  static const staffBoard = 'staff.get_board';
  static const staffStartClass = 'staff.start_class';
  static const staffEndClass = 'staff.end_class';

  /// Called without the token.
  static const public = {appConfig, login, staffLogin};
}
