import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/data/providers.dart';
import '../features/home/application/children.dart';
import '../features/settings/application/locale.dart';
import '../features/settings/application/theme_mode.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme/app_theme.dart';

/// App strings plus Material / Cupertino / widgets strings from the split
/// material_ui and cupertino_ui packages (the generated list still points at
/// the deprecated flutter_localizations copies).
const appLocalizationsDelegates = <LocalizationsDelegate<Object?>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];

class BBParentApp extends ConsumerStatefulWidget {
  const BBParentApp({super.key});

  @override
  ConsumerState<BBParentApp> createState() => _BBParentAppState();
}

class _BBParentAppState extends ConsumerState<BBParentApp> {
  StreamSubscription<String>? _taps;

  @override
  void initState() {
    super.initState();
    // A tapped reminder opens Home with that child selected.
    _taps = ref.read(notificationsProvider).taps.listen(_openChild);
  }

  void _openChild(String student) {
    ref.read(selectedChildIdProvider.notifier).select(student);
    ref.read(routerProvider).go(Routes.home);
  }

  @override
  void dispose() {
    _taps?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      title: 'BB Academy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      routerConfig: router,
      builder: (context, child) {
        // Large system text is honoured up to 1.3x; beyond that layouts are kept intact.
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.3)),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
