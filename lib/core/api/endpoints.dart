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
  static const reachedHomeConfirmWithVoice = 'reached_home.confirm_with_voice';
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
  static const homework = 'homework.get_homework';

  // toppers.py
  static const rank = 'toppers.get_rank';

  // fees.py
  static const fees = 'fees.get_fees';
  static const receipts = 'fees.get_receipts';
  static const startPayment = 'fees.start_payment';
  static const confirmPayment = 'fees.confirm_payment';

  // account.py
  static const account = 'account.get_account';
  static const updateDevice = 'account.update_device';
  static const logoutAllDevices = 'account.logout_all_devices';

  // activity.py
  static const recordOpen = 'activity.record_open';


  /// Called without the token.
  static const public = {appConfig, login};
}
