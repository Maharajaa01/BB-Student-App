import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/data/providers.dart';
import '../../../l10n/app_localizations.dart';

const supportedLanguageCodes = ['en', 'ta'];

/// The chosen language; null follows the phone.
final localeProvider = NotifierProvider<LocaleController, Locale?>(LocaleController.new);

class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final code = ref.read(appPrefsProvider).localeCode;
    final locale = code == null ? null : Locale(code);
    _applyIntl(locale);
    return locale;
  }

  Future<void> set(String code) async {
    final locale = Locale(code);
    _applyIntl(locale);
    state = locale;
    await ref.read(appPrefsProvider).setLocaleCode(code);
  }

  static void _applyIntl(Locale? locale) {
    final code = (locale ?? PlatformDispatcher.instance.locale).languageCode;
    Intl.defaultLocale = code == 'ta' ? 'ta_IN' : 'en_IN';
  }
}

/// The language actually in use (chosen, else the phone's if supported, else English).
final effectiveLocaleProvider = Provider<Locale>((ref) {
  final chosen = ref.watch(localeProvider);
  if (chosen != null) return chosen;
  final phone = PlatformDispatcher.instance.locale.languageCode;
  return Locale(supportedLanguageCodes.contains(phone) ? phone : 'en');
});

/// Strings for code that has no BuildContext (notifications).
final stringsProvider = Provider<AppLocalizations>(
  (ref) => lookupAppLocalizations(ref.watch(effectiveLocaleProvider)),
);
