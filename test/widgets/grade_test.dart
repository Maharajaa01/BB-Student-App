import 'package:bb_academy_parent/app/app.dart' show appLocalizationsDelegates;
import 'package:bb_academy_parent/app/theme/app_theme.dart';
import 'package:bb_academy_parent/core/grade/grade.dart';
import 'package:bb_academy_parent/core/grade/grade_widgets.dart';
import 'package:bb_academy_parent/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('percentages fall into the management bands', () {
    expect(Grade.of(null), isNull);
    expect(Grade.of(100), Grade.excellent);
    expect(Grade.of(99.9), Grade.veryGood);
    expect(Grade.of(91), Grade.veryGood);
    expect(Grade.of(90.5), Grade.veryGood);
    expect(Grade.of(90), Grade.good);
    expect(Grade.of(76), Grade.good);
    expect(Grade.of(75), Grade.needsImprovement);
    expect(Grade.of(51), Grade.needsImprovement);
    expect(Grade.of(50), Grade.critical);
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
    expect(find.text('Needs Improvement!'), findsOneWidget);
    expect(find.textContaining('missing several classes'), findsOneWidget);
  });

  testWidgets('study and tests use "Immediate" for the red step', (tester) async {
    await pumpCard(tester, GradeArea.tests, 40);
    expect(find.text('Immediate Attention Required!'), findsOneWidget);
    await pumpCard(tester, GradeArea.attendance, 40);
    expect(find.text('Critical Attention Required!'), findsOneWidget);
  });

  testWidgets('discipline adds its headline', (tester) async {
    await pumpCard(tester, GradeArea.discipline, 100);
    expect(find.text('Excellent!'), findsOneWidget);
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
    expect(find.text('Immediate Attention Required!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tamil renders without overflow', (tester) async {
    await pumpCard(tester, GradeArea.discipline, 60, locale: 'ta');
    expect(tester.takeException(), isNull);
  });
}
