import 'package:pub_semver/pub_semver.dart';

/// Parses "1", "1.2", "1.2.3", "1.2.3+4" or "v1.2.3" into a [Version].
Version? parseAppVersion(String? input) {
  if (input == null) return null;
  var s = input.trim();
  if (s.isEmpty) return null;
  if (s.startsWith('v') || s.startsWith('V')) s = s.substring(1);
  // Build numbers do not decide whether an update is needed.
  s = s.split('+').first;
  final core = s.split('-').first;
  final parts = core.split('.');
  if (parts.any((p) => int.tryParse(p) == null)) return null;
  while (parts.length < 3) {
    parts.add('0');
  }
  try {
    return Version.parse(parts.take(3).join('.'));
  } catch (_) {
    return null;
  }
}

/// -1 if [a] < [b], 0 if equal or either cannot be read, 1 if [a] > [b].
int compareAppVersions(String? a, String? b) {
  final va = parseAppVersion(a);
  final vb = parseAppVersion(b);
  if (va == null || vb == null) return 0;
  return va.compareTo(vb).sign;
}

enum UpdateStatus { none, optional, required }

UpdateStatus updateStatusFor({
  required String current,
  String? minVersion,
  String? latestVersion,
}) {
  if (compareAppVersions(current, minVersion) < 0) return UpdateStatus.required;
  if (compareAppVersions(current, latestVersion) < 0) return UpdateStatus.optional;
  return UpdateStatus.none;
}
