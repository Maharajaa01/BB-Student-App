import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/providers.dart';
import '../../core/widgets/context_ext.dart';
import '../../core/widgets/states.dart';
import '../../design/components/app_nav_bar.dart';
import '../activity/application/app_open.dart';
import '../activity/presentation/away_reminder_dialog.dart';
import '../auth/application/session.dart';
import '../auth/data/auth_repository.dart';
import '../home/application/children.dart';
import 'notification_permission.dart';

/// Bottom navigation: Home · Academics · Fees · Profile.
class ShellScaffold extends ConsumerStatefulWidget {
  const ShellScaffold({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<ShellScaffold> createState() => _ShellScaffoldState();
}

class _ShellScaffoldState extends ConsumerState<ShellScaffold> {
  static bool _deviceReported = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Every return to the app counts as an open (Parent App Activity report).
    _lifecycle = AppLifecycleListener(onResume: _recordOpen);
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterFirstFrame());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Logs the open; after a week or more away, reminds the parent on Home
  /// to check on their child every day.
  Future<void> _recordOpen({bool justSignedIn = false}) async {
    final days = await ref.read(appOpenTrackerProvider).recordOpen();
    // Straight after signing in is a welcome, not the moment to scold.
    if (days == null || justSignedIn || !mounted || !ref.read(sessionProvider).signedIn) return;
    // On a cold start the children may still be loading: wait so the popup can name the child.
    try {
      await ref.read(childrenProvider.future);
    } catch (_) {}
    if (!mounted) return;
    final kids = ref.read(childListProvider);
    final name = kids.length == 1 ? kids.first.firstName : null;
    final look = await showAwayReminder(context, days: days, childName: name);
    if (look && mounted) widget.shell.goBranch(0, initialLocation: true);
  }

  Future<void> _afterFirstFrame() async {
    final signedInNow = ref.read(sessionProvider).justSignedIn;
    final opened = _recordOpen(justSignedIn: signedInNow);
    // Once per launch: keeps app version / device name / push token current.
    if (!_deviceReported) {
      _deviceReported = true;
      ref.read(authRepositoryProvider).updateDevice().ignore();
    }
    // Right after the first sign-in: explain, then ask for notifications.
    final session = ref.read(sessionProvider);
    final prefs = ref.read(appPrefsProvider);
    if (session.justSignedIn && !prefs.askedNotificationPermission && mounted) {
      await prefs.setAskedNotificationPermission();
      if (mounted) await askNotificationPermission(context, ref);
    }
    ref.read(sessionProvider.notifier).clearJustSignedIn();
    await opened;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final tabs = [
      (Icons.home_outlined, Icons.home_rounded, l.tabHome),
      (Icons.auto_stories_outlined, Icons.auto_stories_rounded, l.tabAcademics),
      (Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_rounded, l.tabFees),
      (Icons.person_outline_rounded, Icons.person_rounded, l.tabProfile),
    ];
    final index = widget.shell.currentIndex;
    void select(int i) {
      if (i != index) HapticFeedback.selectionClick();
      widget.shell.goBranch(i, initialLocation: i == index);
    }

    final body = Column(
      children: [
        // Sits under the status bar; the tab screens handle their own safe area.
        const SafeArea(bottom: false, child: OfflineBanner()),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: ref.watch(offlineProvider).value ?? false,
            child: widget.shell,
          ),
        ),
      ],
    );

    // Tablets and the web: a side rail, content kept to a readable width by each tab.
    if (MediaQuery.sizeOf(context).width >= 720) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: select,
              labelType: NavigationRailLabelType.all,
              groupAlignment: -0.85,
              destinations: [
                for (final (icon, selected, label) in tabs)
                  NavigationRailDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: Text(label)),
              ],
            ),
            VerticalDivider(width: 1, color: p.hairline),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: AppNavBar(
        selectedIndex: index,
        onSelected: select,
        items: [
          for (final (icon, selected, label) in tabs)
            AppNavItem(icon: icon, selectedIcon: selected, label: label),
        ],
      ),
    );
  }
}
