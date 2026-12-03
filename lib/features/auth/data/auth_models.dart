import '../../../core/data/child.dart';
import '../../../core/utils/json.dart';

class AppConfigData {
  const AppConfigData({
    this.apiVersion,
    this.minVersion,
    this.latestVersion,
    this.maintenance = false,
    this.supportMobile,
    this.academyName,
    this.loginMode = 'password',
    this.forgotPassword,
    this.otpLength = 6,
    this.resendAfter = 30,
  });

  final String? apiVersion;
  final String? minVersion;
  final String? latestVersion;
  final bool maintenance;
  final String? supportMobile;
  final String? academyName;

  /// "password" or "otp".
  final String loginMode;
  final String? forgotPassword;
  final int otpLength;
  final int resendAfter;

  bool get isOtp => loginMode == 'otp';

  factory AppConfigData.fromJson(J j) => AppConfigData(
        apiVersion: j.str('api_version'),
        minVersion: j.str('min_version'),
        latestVersion: j.str('latest_version'),
        maintenance: j.boolean('maintenance'),
        supportMobile: j.str('support_mobile'),
        academyName: j.str('academy_name'),
        loginMode: j.str('login_mode') ?? 'password',
        forgotPassword: j.str('forgot_password'),
        otpLength: j.integer('otp_length') ?? 6,
        resendAfter: j.integer('resend_after') ?? 30,
      );
}

class ParentInfo {
  const ParentInfo({this.mobile, this.name, this.relation});

  final String? mobile;
  final String? name;
  final String? relation;

  factory ParentInfo.fromJson(J j) =>
      ParentInfo(mobile: j.str('mobile'), name: j.str('name'), relation: j.str('relation'));
}

class LoginResult {
  const LoginResult({
    required this.token,
    required this.parent,
    required this.mustChangePassword,
    required this.children,
    required this.raw,
  });

  final String token;
  final ParentInfo parent;
  final bool mustChangePassword;
  final List<Child> children;
  final JsonMap raw;

  static LoginResult? tryParse(J j) {
    final token = j.str('token');
    if (token == null) return null;
    return LoginResult(
      token: token,
      parent: ParentInfo.fromJson(j.obj('parent')),
      mustChangePassword: j.boolean('must_change_password'),
      children: Child.listFrom(j, 'children'),
      raw: j.raw,
    );
  }
}

class StaffLoginResult {
  const StaffLoginResult({required this.token, this.user, this.fullName});

  final String token;
  final String? user;
  final String? fullName;

  static StaffLoginResult? tryParse(J j) {
    final token = j.str('token');
    if (token == null) return null;
    final staff = j.obj('staff');
    return StaffLoginResult(token: token, user: staff.str('user'), fullName: staff.str('full_name'));
  }
}

class DeviceSession {
  const DeviceSession({
    this.id,
    this.deviceName,
    this.platform,
    this.appVersion,
    this.lastActive,
    this.thisDevice = false,
  });

  final String? id;
  final String? deviceName;
  final String? platform;
  final String? appVersion;
  final DateTime? lastActive;
  final bool thisDevice;

  factory DeviceSession.fromJson(J j) => DeviceSession(
        id: j.str('name'),
        deviceName: j.str('device_name'),
        platform: j.str('platform'),
        appVersion: j.str('app_version'),
        lastActive: j.dateTime('last_active'),
        thisDevice: j.boolean('this_device'),
      );
}

class AccountData {
  const AccountData({this.mobile, this.children = const [], this.devices = const [], this.supportMobile});

  final String? mobile;
  final List<Child> children;
  final List<DeviceSession> devices;
  final String? supportMobile;

  factory AccountData.fromJson(J j) => AccountData(
        mobile: j.str('mobile'),
        children: Child.listFrom(j, 'children'),
        devices: j.listOf('devices', DeviceSession.fromJson),
        supportMobile: j.str('support_mobile'),
      );
}
