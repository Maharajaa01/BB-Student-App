import 'package:bb_academy_parent/app/app.dart';
import 'package:bb_academy_parent/app/theme/app_theme.dart';
import 'package:bb_academy_parent/features/home/presentation/birthday.dart';
import 'package:bb_academy_parent/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('joins names', () {
    expect(joinBirthdayNames(['Asha']), 'Asha');
    expect(joinBirthdayNames(['Asha', 'Ravi']), 'Asha & Ravi');
    expect(joinBirthdayNames(['Asha', 'Ravi', 'Mia']), 'Asha, Ravi & Mia');
  });

  for (final locale in const [Locale('en'), Locale('ta')]) {
    testWidgets('banner opens the celebration on a small screen (${locale.languageCode})', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Padding(
                padding: const EdgeInsets.all(16),
                child: BirthdayBanner(
                  names: 'Priya',
                  onTap: () => showBirthdayCelebration(context, names: 'Priya'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(BirthdayBanner));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ConfettiBurst), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.tap(find.text(lookupAppLocalizations(locale).birthdayThanks));
      // The cake loops, so no pumpAndSettle: start the closing animation, run it, then rebuild.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.byType(ConfettiBurst), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
