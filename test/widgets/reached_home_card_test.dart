import 'package:bb_academy_parent/app/app.dart';
import 'package:bb_academy_parent/app/theme/app_theme.dart';
import 'package:bb_academy_parent/core/utils/json.dart';
import 'package:bb_academy_parent/features/reached_home/data/reached_home_models.dart';
import 'package:bb_academy_parent/features/reached_home/presentation/reached_home_card.dart';
import 'package:bb_academy_parent/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fixtures.dart' as fx;

Future<({int confirms})> pumpCard(
  WidgetTester tester,
  String state, {
  bool busy = false,
  DateTime? now,
}) async {
  var confirms = 0;
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: ReachedHomeCard(
            state: ReachedHomeState.fromJson(J(fx.reachedHomeState(state))),
            childName: 'Priya',
            busy: busy,
            now: now == null ? null : () => now,
            onConfirm: () => confirms++,
            onHistory: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return (confirms: confirms);
}

void main() {
  // 7:00 PM IST, half an hour before the button opens.
  final beforeOpen = DateTime.utc(2026, 12, 3, 13, 0);

  testWidgets('pending: mint card with an enabled button', (tester) async {
    await pumpCard(tester, 'pending');
    expect(find.byKey(const ValueKey('rh-pending')), findsOneWidget);
    expect(find.text('Has Priya reached home?'), findsOneWidget);
    expect(find.text('Tuition ended at 7:30 PM'), findsOneWidget);
    expect(find.text("It's past the usual time"), findsNothing);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNotNull);
  });

  testWidgets('pending: tapping confirms', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ReachedHomeCard(
            state: ReachedHomeState.fromJson(J(fx.reachedHomeState('pending'))),
            childName: 'Priya',
            onConfirm: () => taps++,
            onHistory: () {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('Reached Home').last);
    expect(taps, 1);
  });

  testWidgets('busy: the button is disabled while the call runs', (tester) async {
    await pumpCard(tester, 'pending', busy: true);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
  });

  testWidgets('overdue: red outline text, button still enabled', (tester) async {
    await pumpCard(tester, 'overdue');
    expect(find.byKey(const ValueKey('rh-overdue')), findsOneWidget);
    expect(find.text("It's past the usual time"), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNotNull);
  });

  testWidgets('not_yet: message, countdown and a disabled button', (tester) async {
    await pumpCard(tester, 'not_yet', now: beforeOpen);
    expect(find.byKey(const ValueKey('rh-not-yet')), findsOneWidget);
    expect(find.text('Tuition ends at 07:30 PM. You can confirm after that.'), findsOneWidget);
    expect(find.text('Opens in 30 min'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
  });

  testWidgets('confirmed: green check, message and location badge', (tester) async {
    await pumpCard(tester, 'confirmed');
    expect(find.byKey(const ValueKey('rh-confirmed')), findsOneWidget);
    expect(find.text('Reached home at 07:52 PM'), findsOneWidget);
    expect(find.text('At home'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('not_applicable: the message and a disabled button', (tester) async {
    await pumpCard(tester, 'not_applicable');
    expect(find.byKey(const ValueKey('rh-quiet')), findsOneWidget);
    expect(find.text('Holiday today: Karthigai Deepam'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
  });

  testWidgets('missed: a quiet line with the message', (tester) async {
    await pumpCard(tester, 'missed');
    expect(find.byKey(const ValueKey('rh-quiet')), findsOneWidget);
    expect(find.text('Reached Home was not confirmed on this day.'), findsOneWidget);
  });
}
