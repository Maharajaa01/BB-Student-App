import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/providers.dart';
import '../../core/widgets/context_ext.dart';
import '../../core/widgets/states.dart';
import '../auth/application/session.dart';
import '../auth/data/auth_repository.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterFirstFrame());
  }

  Future<void> _afterFirstFrame() async {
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
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: Column(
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
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.shell.currentIndex,
        onDestinationSelected: (i) => widget.shell.goBranch(i, initialLocation: i == widget.shell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l.tabHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.school_outlined),
            selectedIcon: const Icon(Icons.school_rounded),
            label: l.tabAcademics,
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet_rounded),
            label: l.tabFees,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l.tabProfile,
          ),
        ],
      ),
    );
  }
}
