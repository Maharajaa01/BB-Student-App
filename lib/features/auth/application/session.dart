import 'dart:async';
import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/api/endpoints.dart';
import '../../../core/data/providers.dart';
import '../../../core/storage/cache_store.dart';
import '../data/auth_models.dart';
import '../data/auth_repository.dart';

enum SessionStatus { signedOut, signedIn }

class SessionState {
  const SessionState({
    required this.status,
    this.mustChangePassword = false,
    this.notice,
    this.justSignedIn = false,
    this.isStaff = false,
  });

  final SessionStatus status;
  final bool mustChangePassword;

  /// Shown on the Login screen after the server ended the session.
  final String? notice;

  /// True right after a password sign-in (drives the notification explainer).
  final bool justSignedIn;

  /// Signed in to the staff side (class start/end and the Reached Home board).
  final bool isStaff;

  bool get signedIn => status == SessionStatus.signedIn;
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);

class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    final token = ref.read(secureStoreProvider).token;
    if (token == null || token.isEmpty) return const SessionState(status: SessionStatus.signedOut);
    if (ref.read(appPrefsProvider).isStaff) {
      return const SessionState(status: SessionStatus.signedIn, isStaff: true);
    }
    return SessionState(
      status: SessionStatus.signedIn,
      mustChangePassword: ref.read(appPrefsProvider).mustChangePassword,
    );
  }

  Future<void> signIn(LoginResult result) async {
    final prefs = ref.read(appPrefsProvider);
    // A different parent may have used this phone before.
    await ref.read(cacheStoreProvider).clear();
    await ref.read(secureStoreProvider).saveToken(result.token);
    await prefs.setMustChangePassword(result.mustChangePassword);
    await prefs.setParentName(result.parent.name);
    final selected = prefs.selectedChild;
    if (result.children.isNotEmpty && !result.children.any((c) => c.id == selected)) {
      await prefs.setSelectedChild(result.children.first.id);
    }
    // Seed the switcher so Home paints at once.
    await ref.read(cacheStoreProvider).write(CacheStore.key(Endpoints.children), {
      'parent': result.raw['parent'],
      'children': result.raw['children'],
    });
    state = SessionState(
      status: SessionStatus.signedIn,
      mustChangePassword: result.mustChangePassword,
      justSignedIn: true,
    );
  }

  Future<void> signInStaff(StaffLoginResult result) async {
    final prefs = ref.read(appPrefsProvider);
    await ref.read(cacheStoreProvider).clear();
    await prefs.clearSession();
    await ref.read(notificationsProvider).cancelAll();
    await prefs.setStaff(true);
    await prefs.setStaffName(result.fullName);
    await ref.read(secureStoreProvider).saveToken(result.token);
    state = const SessionState(status: SessionStatus.signedIn, isStaff: true);
  }

  Future<void> passwordChanged() async {
    await ref.read(appPrefsProvider).setMustChangePassword(false);
    state = SessionState(status: SessionStatus.signedIn, justSignedIn: state.justSignedIn);
  }

  void clearJustSignedIn() {
    if (state.justSignedIn) {
      state = SessionState(
        status: state.status,
        mustChangePassword: state.mustChangePassword,
        isStaff: state.isStaff,
      );
    }
  }

  /// The server said the session is no longer valid (401).
  Future<void> expire(String? message) async {
    if (!state.signedIn) return;
    await _clearLocal();
    state = SessionState(status: SessionStatus.signedOut, notice: message);
  }

  /// Sign out from Settings. Ends the server session if it can.
  Future<void> signOut() async {
    try {
      await ref.read(authRepositoryProvider).logout(staff: state.isStaff);
    } catch (_) {
      // Offline or already expired: still sign out here.
    }
    await _clearLocal();
    state = const SessionState(status: SessionStatus.signedOut);
  }

  /// After "Sign out of all devices" the server already revoked this session.
  Future<void> signedOutEverywhere() async {
    await _clearLocal();
    state = const SessionState(status: SessionStatus.signedOut);
  }

  Future<void> _clearLocal() async {
    await ref.read(secureStoreProvider).clearToken();
    await ref.read(cacheStoreProvider).clear();
    await ref.read(appPrefsProvider).clearSession();
    await ref.read(notificationsProvider).cancelAll();
    unawaited(_clearFiles());
  }

  /// Children's photos and downloaded receipts are personal data too.
  /// Best effort, in the background: never holds up signing out.
  static Future<void> _clearFiles() async {
    try {
      await DefaultCacheManager().emptyCache();
    } catch (_) {}
    try {
      final docs = await getApplicationDocumentsDirectory();
      final receipts = Directory('${docs.path}/receipts');
      if (receipts.existsSync()) await receipts.delete(recursive: true);
    } catch (_) {}
  }
}
