import 'package:bb_academy_parent/app/theme/app_theme.dart';
import 'package:bb_academy_parent/design/components/app_nav_bar.dart';
import 'package:bb_academy_parent/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart' show debugDisableShadows;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The bottom bar at the narrowest supported phone (320 px), light and dark,
/// in English and Tamil, with each tab selected in turn.
/// Regenerate with: flutter test --update-goldens test/goldens
void main() {
  for (final brightness in Brightness.values) {
    final name = 'nav_bar_320_${brightness.name}';
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      tester.view.physicalSize = const Size(320, 4 * 2 * 84);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      Widget bar(String locale, int selected) {
        final l = lookupAppLocalizations(Locale(locale));
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: AppNavBar(
            selectedIndex: selected,
            onSelected: (_) {},
            items: [
              AppNavItem(icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: l.tabHome),
              AppNavItem(
                icon: Icons.auto_stories_outlined,
                selectedIcon: Icons.auto_stories_rounded,
                label: l.tabAcademics,
              ),
              AppNavItem(
                icon: Icons.account_balance_wallet_outlined,
                selectedIcon: Icons.account_balance_wallet_rounded,
                label: l.tabFees,
              ),
              AppNavItem(icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded, label: l.tabProfile),
            ],
          ),
        );
      }

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: brightness == Brightness.dark ? AppTheme.dark() : AppTheme.light(),
          home: Scaffold(
            body: Column(
              children: [
                for (final locale in ['en', 'ta'])
                  for (var i = 0; i < 4; i++) bar(locale, i),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/$name.png'));
      debugDisableShadows = true;
    });
  }
}
