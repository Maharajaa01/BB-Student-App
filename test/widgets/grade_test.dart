import 'package:bb_academy_parent/app/app.dart' show appLocalizationsDelegates;
import 'package:bb_academy_parent/app/theme/app_theme.dart';
import 'package:bb_academy_parent/core/grade/grade.dart';
import 'package:bb_academy_parent/core/grade/grade_widgets.dart';
import 'package:bb_academy_parent/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('percentages fall into the five modes', () {
    expect(Grade.of(null), isNull);
    expect(Grade.of(100), Grade.excellent);
    expect(Grade.of(91), Grade.excellent);
    expect(Grade.of(90.5), Grade.excellent);
    expect(Grade.of(90), Grade.veryGood);
    expect(Grade.of(81), Grade.veryGood);
    expect(Grade.of(80), Grade.good);
    expect(Grade.of(71), Grade.good);
    expect(Grade.of(70), Grade.needsImprovement);
    expect(Grade.of(61), Grade.needsImprovement);
    expect(Grade.of(60), Grade.critical);
    expect(Grade.of(0), Grade.critical);
  });

  Future<void> pumpCard(WidgetTester tester, GradeArea area, double? pct, {String locale = 'en'}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: Locale(locale),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(child: GradeSummaryCard(area: area, percentage: pct)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('card shows the rating and the academy advice', (tester) async {
    await pumpCard(tester, GradeArea.attendance, 66.7);
    expect(find.text('Distraction Mode'), findsOneWidget);
    expect(find.text('⚠️'), findsOneWidget);
    expect(find.textContaining('missing several classes'), findsOneWidget);
  });

  testWidgets('every page uses the same mode names', (tester) async {
    await pumpCard(tester, GradeArea.tests, 40);
    expect(find.text('Danger Mode'), findsOneWidget);
    await pumpCard(tester, GradeArea.attendance, 85);
    expect(find.text('Hardworking Mode'), findsOneWidget);
    await pumpCard(tester, GradeArea.study, 75);
    expect(find.text('Improving Mode'), findsOneWidget);
  });

  testWidgets('discipline adds its headline', (tester) async {
    await pumpCard(tester, GradeArea.discipline, 100);
    expect(find.text('Winning Mode'), findsOneWidget);
    expect(find.text('Excellent Discipline!'), findsOneWidget);
  });

  testWidgets('no percentage: no rating, no advice', (tester) async {
    await pumpCard(tester, GradeArea.study, null);
    expect(find.text('Not enough records this month to rate.'), findsOneWidget);
  });

  testWidgets('the info button opens the full scale with the child marked', (tester) async {
    await pumpCard(tester, GradeArea.study, 95);
    await tester.tap(find.byIcon(Icons.info_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Study performance feedback'), findsOneWidget);
    expect(find.textContaining('Your child'), findsWidgets);
    expect(find.text('Danger Mode'), findsOneWidget);
    expect(find.text('91% to 100%'.replaceAll(' to ', '\nto\n')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tamil renders without overflow', (tester) async {
    await pumpCard(tester, GradeArea.discipline, 60, locale: 'ta');
    expect(tester.takeException(), isNull);
  });
}
