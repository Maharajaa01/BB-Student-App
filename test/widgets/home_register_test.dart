import 'package:bb_academy_parent/app/app.dart';
import 'package:bb_academy_parent/app/theme/app_theme.dart';
import 'package:bb_academy_parent/features/home/data/dashboard_models.dart';
import 'package:bb_academy_parent/features/home/presentation/day_register.dart';
import 'package:bb_academy_parent/features/home/presentation/home_screen.dart';
import 'package:bb_academy_parent/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the fees entry inside a real context (palette + English strings).
Future<RegisterEntry> feesFor(WidgetTester tester, FeesCard fees) async {
  late RegisterEntry entry;
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          entry = feesEntry(context, fees);
          return const SizedBox();
        },
      ),
    ),
  );
  await tester.pump();
  return entry;
}

void main() {
  group('Home fees card says one thing', () {
    testWidgets('due now: the amount, as an alert', (tester) async {
      final e = await feesFor(
        tester,
        FeesCard(dueNow: 3000, overdueMonths: 1, nextDue: NextDue(amount: 3000, dueDate: DateTime(2027, 1, 5))),
      );
      expect(e.urgent, isTrue);
      expect(e.label, 'Fees due');
      expect(e.figure, contains('3,000'));
      expect(e.note, contains('1 month overdue'));
    });

    testWidgets('due now: says when the unpaid fee was due', (tester) async {
      final e = await feesFor(
        tester,
        FeesCard(dueNow: 3000, overdueMonths: 1, oldestDue: NextDue(amount: 3000, dueDate: DateTime(2026, 12, 5))),
      );
      expect(e.note, startsWith('Was due on 5'));
      expect(e.note, contains('Dec'));
    });

    testWidgets('nothing due, an instalment coming: never "All paid"', (tester) async {
      final e = await feesFor(tester, FeesCard(nextDue: NextDue(amount: 2500, dueDate: DateTime(2027, 1, 5))));
      expect(e.urgent, isFalse);
      expect(e.figure, isNot('All paid'));
      expect(e.figure, contains('2,500'));
      expect(e.caption, 'Next due');
      expect(e.note, startsWith('Nothing to pay now. Next due on 5'));
    });

    testWidgets('nothing due, nothing coming: All paid', (tester) async {
      final e = await feesFor(tester, const FeesCard());
      expect(e.urgent, isFalse);
      expect(e.figure, 'All paid');
      expect(e.caption, isNull);
      expect(e.note, 'Nothing to pay right now. Thank you!');
    });
  });

  test('tidyName title-cases shouted or lower-case Latin names only', () {
    expect(tidyName('PRIYA RAMAN'), 'Priya Raman');
    expect(tidyName('arjun  raman'), 'Arjun Raman');
    expect(tidyName('McDonald'), 'McDonald');
    expect(tidyName('பிரியா'), 'பிரியா');
  });
}
