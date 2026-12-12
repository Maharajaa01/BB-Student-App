import 'dart:async';
import 'dart:io';

import 'package:bb_academy_parent/app/app.dart';
import 'package:bb_academy_parent/app/router.dart';
import 'package:bb_academy_parent/design/components/app_nav_bar.dart';
import 'package:bb_academy_parent/features/academics/application/academics_tab.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart' as fx;
import '../helpers/harness.dart';
import '../helpers/routes.dart';
import 'screen_tour_test.dart' show settle, tourRoutes;

/// Visits every screen on small phones, with large text and in Tamil, and
/// fails when anything painted is out of place:
///   * a layout overflow (the yellow-black stripes),
///   * two texts / icons drawn over each other,
///   * text cut off by its box without an ellipsis.
/// Tall variants lay out whole screens so content below the fold is checked too.
typedef Audit = ({String name, Size size, String locale, double textScale, Brightness brightness});

const audits = <Audit>[
  (name: '320x568_en_1.0', size: Size(320, 568), locale: 'en', textScale: 1.0, brightness: Brightness.light),
  (name: '320x568_en_1.3', size: Size(320, 568), locale: 'en', textScale: 1.3, brightness: Brightness.light),
  (name: '320x568_ta_1.3', size: Size(320, 568), locale: 'ta', textScale: 1.3, brightness: Brightness.light),
  (name: '320xtall_en_1.3', size: Size(320, 2600), locale: 'en', textScale: 1.3, brightness: Brightness.light),
  (name: '320xtall_ta_1.3', size: Size(320, 2600), locale: 'ta', textScale: 1.3, brightness: Brightness.light),
  (name: '360xtall_en_1.0', size: Size(360, 2600), locale: 'en', textScale: 1.0, brightness: Brightness.light),
  (name: '360xtall_ta_1.0', size: Size(360, 2600), locale: 'ta', textScale: 1.0, brightness: Brightness.dark),
  (name: '390x844_en_1.0', size: Size(390, 844), locale: 'en', textScale: 1.0, brightness: Brightness.dark),
  (name: '390x844_ta_1.3', size: Size(390, 844), locale: 'ta', textScale: 1.3, brightness: Brightness.light),
];

void main() {
  late Directory docs;
  setUp(() {
    docs = Directory.systemTemp.createTempSync('bb_audit');
    PathProviderPlatform.instance = FakePathProvider(docs);
  });
  tearDown(() => docs.deleteSync(recursive: true));

  for (final a in audits) {
    testWidgets('layout ${a.name}', (tester) async {
      tester.platformDispatcher
        ..platformBrightnessTestValue = a.brightness
        ..textScaleFactorTestValue = a.textScale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final problems = <String>[];
      final errors = <String>[];
      final oldOnError = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d.exceptionAsString().split('\n').first);
      addTearDown(() => FlutterError.onError = oldOnError);

      await pumpApp(
        tester,
        FakeApi(tourRoutes()),
        token: 'test-token-123',
        size: a.size,
        prefs: {
          'selected_child': fx.studentA,
          'parent_name': 'Lakshmi',
          'asked_notification_permission': true,
          'locale': a.locale,
        },
      );
      await pumpUntil(tester, find.byType(AppNavBar));
      await settle(tester);

      final container = ProviderScope.containerOf(tester.element(find.byType(BBParentApp)));
      final router = container.read(routerProvider);

      Future<void> check(String screen) async {
        await settle(tester);
        for (final e in errors) {
          problems.add('$screen: $e');
        }
        errors.clear();
        problems.addAll(auditPaint(tester, a.size).map((p) => '$screen: $p'));
      }

      await check('home');
      for (final tab in AcademicsTab.values) {
        container.read(academicsTabProvider.notifier).set(tab);
        router.go(Routes.academics);
        await check('academics/${tab.name}');
      }
      unawaited(router.push('/test/SPT-1'));
      await check('test detail');
      router.pop();
      router.go(Routes.fees);
      await check('fees');
      unawaited(router.push(Routes.receipts));
      await check('receipts');
      router.pop();
      router.go(Routes.profile);
      await check('profile');
      unawaited(router.push(Routes.settings));
      await check('settings');
      router.pop();
      router.go(Routes.home);
      unawaited(router.push(Routes.history));
      await check('reached home history');
      router.pop();
      unawaited(router.push(Routes.homeLocation));
      await check('home location');
      router.pop();
      await settle(tester);

      FlutterError.onError = oldOnError;
      if (problems.isNotEmpty) fail('Layout problems at ${a.name}:\n  ${problems.toSet().join('\n  ')}');
    });
  }

  // Every Reached Home state, one child, home not set, smallest phone, large text.
  for (final rh in ['pending', 'overdue', 'not_yet', 'confirmed', 'not_applicable', 'missed']) {
    for (final locale in ['en', 'ta']) {
      testWidgets('layout home rh=$rh $locale 320x568 1.3', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final errors = <String>[];
        final oldOnError = FlutterError.onError;
        FlutterError.onError = (d) => errors.add(d.exceptionAsString().split('\n').first);
        addTearDown(() => FlutterError.onError = oldOnError);
        const size = Size(320, 2000);
        await pumpApp(
          tester,
          FakeApi(appRoutes(rhState: rh, homeSet: false)),
          token: 'test-token-123',
          size: size,
          prefs: {
            'selected_child': fx.studentA,
            'parent_name': 'Lakshmi',
            'asked_notification_permission': true,
            'locale': locale,
          },
        );
        await pumpUntil(tester, find.byType(AppNavBar));
        await settle(tester);
        final problems = [...errors, ...auditPaint(tester, size)];
        FlutterError.onError = oldOnError;
        if (problems.isNotEmpty) fail('Layout problems:\n  ${problems.join('\n  ')}');
      });
    }
  }

  // The management's grade sheet (bottom sheet) on the smallest phone.
  for (final locale in ['en', 'ta']) {
    testWidgets('layout grade sheet $locale 320x568 1.3', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      const size = Size(320, 568);
      await pumpApp(
        tester,
        FakeApi(tourRoutes()),
        token: 'test-token-123',
        size: size,
        prefs: {'selected_child': fx.studentA, 'asked_notification_permission': true, 'locale': locale},
      );
      await pumpUntil(tester, find.byType(AppNavBar));
      final container = ProviderScope.containerOf(tester.element(find.byType(BBParentApp)));
      container.read(academicsTabProvider.notifier).set(AcademicsTab.attendance);
      container.read(routerProvider).go(Routes.academics);
      await settle(tester);
      await tester.ensureVisible(find.byIcon(Icons.info_outline_rounded).first);
      await settle(tester);
      await tester.tap(find.byIcon(Icons.info_outline_rounded).first);
      await settle(tester);
      expect(find.byType(BottomSheet), findsOneWidget);
      final problems = auditPaint(tester, size, scope: find.byType(BottomSheet));
      if (problems.isNotEmpty) fail('Layout problems:\n  ${problems.join('\n  ')}');
    });
  }

  testWidgets('layout login 320x568 ta 1.3', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpApp(tester, FakeApi(tourRoutes()), size: const Size(320, 568), prefs: {'locale': 'ta'});
    await pumpUntil(tester, find.byType(TextFormField));
    final problems = auditPaint(tester, const Size(320, 568));
    if (problems.isNotEmpty) fail('Layout problems on login:\n  ${problems.join('\n  ')}');
  });
}

/// Overlapping and clipped text among everything actually painted on screen.
/// With [scope], only text inside it is checked (e.g. a sheet over a dimmed page).
List<String> auditPaint(WidgetTester tester, Size screen, {Finder? scope}) {
  final screenRect = Offset.zero & screen;
  final shown = <({RenderParagraph p, Rect rect, String label, bool icon})>[];
  final problems = <String>[];

  final candidates = scope == null
      ? tester.allRenderObjects.toSet()
      : tester.renderObjectList(find.descendant(of: scope, matching: find.byType(RichText))).toSet();
  for (final ro in candidates) {
    if (ro is! RenderParagraph || !ro.attached || !ro.hasSize || ro.size.isEmpty) continue;
    if (!_painted(ro)) continue;
    final rect = _visibleRect(ro, screenRect);
    if (rect == null) continue;
    final plain = ro.text.toPlainText().trim();
    if (plain.isEmpty) continue;
    final icon = ro.text.style?.fontFamily == 'MaterialIcons';
    // Large faint watermark icons sit behind content on purpose. Judged by
    // their full size: one half scrolled off screen is still a watermark.
    final fullHeight = MatrixUtils.transformRect(ro.getTransformTo(null), ro.paintBounds).height;
    if (icon && fullHeight >= 80) continue;
    final label = icon ? 'icon U+${plain.runes.first.toRadixString(16)}' : '"${_short(plain)}"';
    shown.add((p: ro, rect: rect, label: label, icon: icon));
    if (!icon) {
      final cut = _clipped(ro);
      if (cut != null) problems.add('$label is cut off ($cut)');
    }
  }

  // Bottom bar icons must sit on one line, whatever the label length.
  final navIcons = scope != null || find.byType(AppNavBar).evaluate().isEmpty
      ? <double>[]
      : [
          for (final ro in tester.renderObjectList(
            find.descendant(of: find.byType(AppNavBar), matching: find.byType(Icon)),
          ))
            if (ro is RenderBox) ro.localToGlobal(ro.size.center(Offset.zero)).dy,
        ];
  if (navIcons.isNotEmpty && navIcons.reduce((a, b) => a > b ? a : b) - navIcons.reduce((a, b) => a < b ? a : b) > 0.5) {
    problems.add('bottom bar icons are not aligned: $navIcons');
  }

  for (var i = 0; i < shown.length; i++) {
    for (var j = i + 1; j < shown.length; j++) {
      final a = shown[i];
      final b = shown[j];
      if (a.icon && b.icon) continue;
      final o = a.rect.intersect(b.rect);
      if (o.width > 1.5 && o.height > 3) {
        problems.add('${a.label} overlaps ${b.label} (${o.width.toStringAsFixed(1)}x${o.height.toStringAsFixed(1)})');
      }
    }
  }
  return problems;
}

/// The part of [ro] left on screen after every ancestor's clip (scroll views,
/// rounded cards), in global coordinates; null when nothing is left.
Rect? _visibleRect(RenderObject ro, Rect screen) {
  var rect = MatrixUtils.transformRect(ro.getTransformTo(null), ro.paintBounds);
  RenderObject child = ro;
  var parent = ro.parent;
  while (parent != null) {
    final clip = parent.describeApproximatePaintClip(child);
    if (clip != null) rect = rect.intersect(MatrixUtils.transformRect(parent.getTransformTo(null), clip));
    if (rect.isEmpty) return null;
    child = parent;
    parent = parent.parent;
  }
  rect = rect.intersect(screen);
  return rect.isEmpty || rect.width < 1 || rect.height < 1 ? null : rect;
}

/// False when an ancestor skips painting it (other tabs, covered routes, faded-out children).
bool _painted(RenderObject ro) {
  RenderObject child = ro;
  var parent = ro.parent;
  while (parent != null) {
    if (!parent.paintsChild(child)) return false;
    if (parent is RenderOpacity && parent.opacity == 0) return false;
    child = parent;
    parent = parent.parent;
  }
  return true;
}

/// Why the text does not fit its box, or null when it does (an ellipsis counts as fitting).
String? _clipped(RenderParagraph p) {
  var hasPlaceholder = false;
  p.text.visitChildren((s) {
    if (s is PlaceholderSpan) hasPlaceholder = true;
    return !hasPlaceholder;
  });
  if (hasPlaceholder) return null;
  final ellipsis = p.overflow == TextOverflow.ellipsis;
  final tp = TextPainter(
    text: p.text,
    textAlign: p.textAlign,
    textDirection: p.textDirection,
    textScaler: p.textScaler,
    maxLines: p.maxLines,
    ellipsis: ellipsis ? '…' : null,
    locale: p.locale,
    strutStyle: p.strutStyle,
    textWidthBasis: p.textWidthBasis,
    textHeightBehavior: p.textHeightBehavior,
  )..layout(maxWidth: p.softWrap ? p.size.width : double.infinity);
  try {
    if (tp.height > p.size.height + 1) return 'needs ${tp.height.toStringAsFixed(0)}px height, has ${p.size.height.toStringAsFixed(0)}';
    if (!ellipsis && tp.width > p.size.width + 1) return 'needs ${tp.width.toStringAsFixed(0)}px width, has ${p.size.width.toStringAsFixed(0)}';
    if (!ellipsis && tp.didExceedMaxLines) return 'more than ${p.maxLines} line(s), no ellipsis';
    return null;
  } finally {
    tp.dispose();
  }
}

String _short(String s) => s.length > 40 ? '${s.substring(0, 40)}…' : s.replaceAll('\n', ' ');
