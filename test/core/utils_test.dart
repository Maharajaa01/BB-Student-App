import 'package:bb_academy_parent/core/utils/formatters.dart';
import 'package:bb_academy_parent/core/utils/ist.dart';
import 'package:bb_academy_parent/core/utils/json.dart';
import 'package:bb_academy_parent/core/utils/style_color.dart';
import 'package:bb_academy_parent/core/utils/version.dart';
import 'package:bb_academy_parent/design/theme/app_palette.dart';
import 'package:bb_academy_parent/features/auth/data/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show Brightness;

void main() {
  group('version comparison', () {
    test('compares semantic versions', () {
      expect(compareAppVersions('1.0.0', '1.0.1'), -1);
      expect(compareAppVersions('1.2.0', '1.10.0'), -1);
      expect(compareAppVersions('2.0.0', '1.9.9'), 1);
      expect(compareAppVersions('1.0.0', '1.0.0'), 0);
    });

    test('pads short versions and ignores build numbers and a leading v', () {
      expect(compareAppVersions('1.0', '1.0.0'), 0);
      expect(compareAppVersions('1', '1.0.1'), -1);
      expect(compareAppVersions('1.0.0+7', '1.0.0'), 0);
      expect(compareAppVersions('v1.1.0', '1.0.0'), 1);
    });

    test('unreadable versions never block the app', () {
      expect(compareAppVersions('1.0.0', null), 0);
      expect(compareAppVersions('1.0.0', ''), 0);
      expect(compareAppVersions('1.0.0', 'beta'), 0);
      expect(updateStatusFor(current: '1.0.0', minVersion: 'x', latestVersion: null), UpdateStatus.none);
    });

    test('update status', () {
      expect(updateStatusFor(current: '1.0.0', minVersion: '1.1.0', latestVersion: '1.2.0'), UpdateStatus.required);
      expect(updateStatusFor(current: '1.1.0', minVersion: '1.0.0', latestVersion: '1.2.0'), UpdateStatus.optional);
      expect(updateStatusFor(current: '1.2.0', minVersion: '1.0.0', latestVersion: '1.2.0'), UpdateStatus.none);
    });
  });

  group('style -> colour', () {
    test('maps every server style key', () {
      expect(StatusStyle.parse('success').color, AppPalette.light.green);
      expect(StatusStyle.parse('info').color, AppPalette.light.blue);
      expect(StatusStyle.parse('warning').color, AppPalette.light.orange);
      expect(StatusStyle.parse('danger').color, AppPalette.light.red);
      expect(StatusStyle.parse('muted').color, AppPalette.light.textTertiary);
    });

    test('follows the dark palette', () {
      expect(StatusStyle.success.hueIn(AppPalette.dark), AppPalette.dark.green);
      expect(StatusStyle.danger.hueIn(AppPalette.dark), AppPalette.dark.red);
      expect(StyleColors.of(StatusStyle.info, Brightness.dark).accent, AppPalette.dark.blue);
    });

    test('unknown or missing keys are muted', () {
      expect(StatusStyle.parse(null), StatusStyle.muted);
      expect(StatusStyle.parse('purple'), StatusStyle.muted);
      expect(StatusStyle.parse(' Danger '), StatusStyle.danger);
    });

    test('fee statuses', () {
      for (final s in ['Paid', 'Covered by starting payment', 'No fee']) {
        expect(feeStatusStyle(s), StatusStyle.success, reason: s);
      }
      expect(feeStatusStyle('Partially paid'), StatusStyle.warning);
      expect(feeStatusStyle('Due today'), StatusStyle.warning);
      expect(feeStatusStyle('Overdue'), StatusStyle.danger);
      expect(feeStatusStyle('Upcoming'), StatusStyle.muted);
      expect(feeStatusStyle('Refunded'), StatusStyle.muted);
    });

    test('attendance bands and behaviour ratings', () {
      expect(bandStyle('excellent'), StatusStyle.success);
      expect(bandStyle('good'), StatusStyle.success);
      expect(bandStyle('fair'), StatusStyle.warning);
      expect(bandStyle('poor'), StatusStyle.danger);
      expect(ratingStyle('attention'), StatusStyle.warning);
    });
  });

  group('IST', () {
    test('server datetimes are IST, not UTC', () {
      final t = Ist.parseDateTime('2026-12-03 19:52:10.123456')!;
      expect(t.isUtc, isTrue);
      expect(t, DateTime.utc(2026, 12, 3, 14, 22, 10, 123, 456));
      expect(Fmt.timeOfInstant(t), '7:52 PM');
    });

    test('accepts no seconds, a T separator and a bare date', () {
      expect(Ist.parseDateTime('2026-12-03T07:05'), DateTime.utc(2026, 12, 3, 1, 35));
      expect(Ist.parseDateTime('2026-12-03'), DateTime.utc(2026, 12, 2, 18, 30));
      expect(Ist.parseDateTime('garbage'), isNull);
    });

    test('times', () {
      expect(Fmt.timeString('19:30'), '7:30 PM');
      expect(Fmt.timeString('00:05'), '12:05 AM');
      expect(Fmt.timeString('12:00:00'), '12:00 PM');
      expect(TimeOfDayValue.tryParse('25:00'), isNull);
    });
  });

  group('formatters', () {
    setUp(() => Intl.defaultLocale = 'en_IN');

    test('money uses Indian grouping', () {
      expect(Fmt.money(3000), '₹3,000');
      expect(Fmt.money(125000), '₹1,25,000');
      expect(Fmt.money(1500.5), '₹1,500.50');
      expect(Fmt.money(null), '₹0');
    });

    test('dates', () {
      expect(Fmt.date(DateTime(2026, 10, 24)), '24 Oct 2026');
      expect(Fmt.monthKey('2026-11'), 'November 2026');
    });

    test('percent, ordinal, initials', () {
      expect(Fmt.percent(92.5), '92.5%');
      expect(Fmt.percent(100.0), '100%');
      expect(Fmt.percent(null), '–');
      expect(Fmt.ordinal(1), '1st');
      expect(Fmt.ordinal(12), '12th');
      expect(Fmt.ordinal(23), '23rd');
      expect(Fmt.initials('Lakshmi Priya Raman'), 'LR');
      expect(Fmt.initials(''), '?');
    });
  });

  group('mobile number', () {
    test('strips spaces, +91, 91 and a leading 0', () {
      expect(normalizeMobile('98765 43210'), '9876543210');
      expect(normalizeMobile('+91 98765 43210'), '9876543210');
      expect(normalizeMobile('919876543210'), '9876543210');
      expect(normalizeMobile('09876543210'), '9876543210');
      expect(normalizeMobile('98765'), isNull);
      expect(normalizeMobile(''), isNull);
    });
  });

  group('J (tolerant JSON reader)', () {
    test('reads mistyped values without throwing', () {
      const j = J({'a': '12.5', 'b': 1, 'c': 'true', 'd': '', 'e': 7, 'f': 'x', 'g': [1, null, 'two']});
      expect(j.dbl('a'), 12.5);
      expect(j.boolean('b'), isTrue);
      expect(j.boolean('c'), isTrue);
      expect(j.str('d'), isNull);
      expect(j.str('e'), '7');
      expect(j.integer('f'), isNull);
      expect(j.obj('missing').isEmpty, isTrue);
      expect(j.list('f'), isEmpty);
      expect(j.strings('g'), ['1', 'two']);
    });
  });
}
