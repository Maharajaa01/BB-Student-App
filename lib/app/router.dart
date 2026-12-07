import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/academics/presentation/academics_screen.dart';
import '../features/auth/application/session.dart';
import '../features/auth/presentation/change_password_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/fees/presentation/fees_screen.dart';
import '../features/fees/presentation/receipts_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/home_location/presentation/home_location_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/rank/application/rank_providers.dart';
import '../features/rank/presentation/rank_screen.dart';
import '../features/reached_home/presentation/history_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/shell/shell_scaffold.dart';
import '../features/splash/presentation/blocking_screens.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../features/tests/presentation/test_detail_screen.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const changePassword = '/change-password';
  static const update = '/update';
  static const maintenance = '/maintenance';
  static const home = '/home';
  static const academics = '/academics';
  static const fees = '/fees';
  static const profile = '/profile';
  static const history = '/reached-home-history';
  static const homeLocation = '/home-location';
  static const receipts = '/receipts';
  static const settings = '/settings';
  static String test(String id) => '/test/${Uri.encodeComponent(id)}';
  static const rank = '/rank';
  static String rankFor(RankPeriod period, [String? month]) => Uri(
        path: rank,
        queryParameters: {'period': period.name, 'month': ?month},
      ).toString();

  /// Reachable while signed out.
  static const open = {splash, login, update, maintenance};
}

final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(sessionProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final loc = state.matchedLocation;
      if (loc == Routes.splash || loc == Routes.update || loc == Routes.maintenance) return null;
      if (!session.signedIn) return loc == Routes.login ? null : Routes.login;
      if (session.mustChangePassword) return loc == Routes.changePassword ? null : Routes.changePassword;
      if (loc == Routes.login || loc == Routes.changePassword) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.changePassword, builder: (_, _) => const ChangePasswordScreen()),
      GoRoute(path: Routes.update, builder: (_, _) => const UpdateRequiredScreen()),
      GoRoute(path: Routes.maintenance, builder: (_, _) => const MaintenanceScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellScaffold(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.academics, builder: (_, _) => const AcademicsScreen())],
          ),
          StatefulShellBranch(routes: [GoRoute(path: Routes.fees, builder: (_, _) => const FeesScreen())]),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.profile, builder: (_, _) => const ProfileScreen())],
          ),
        ],
      ),
      GoRoute(
        path: Routes.history,
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, _) => const ReachedHomeHistoryScreen(),
      ),
      GoRoute(
        path: Routes.homeLocation,
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, _) => const HomeLocationScreen(),
      ),
      GoRoute(
        path: Routes.receipts,
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, _) => const ReceiptsScreen(),
      ),
      GoRoute(
        path: Routes.settings,
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, _) => const SettingsScreen(),
      ),
      GoRoute(
        path: Routes.rank,
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, state) => RankScreen(
          initialPeriod: state.uri.queryParameters['period'] == 'month' ? RankPeriod.month : RankPeriod.week,
          initialMonth: state.uri.queryParameters['month'],
        ),
      ),
      GoRoute(
        path: '/test/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, state) => TestDetailScreen(testId: state.pathParameters['id'] ?? ''),
      ),
    ],
  );
});
