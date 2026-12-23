import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'generated/app_localizations.dart';

extension LocalizedContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String carLabel(String value) => switch (value) {
        'Classico' => l10n.classicCar,
        'Esportivo' => l10n.sportsCar,
        'Supercarro' => l10n.supercar,
        'Hipercarro' => l10n.hypercar,
        'Luxo' => l10n.luxury,
        'Modificado' => l10n.modified,
        'Prototipo' => l10n.prototype,
        'Outro' => l10n.other,
        'Comum' => l10n.common,
        'Incomum' => l10n.uncommon,
        'Raro' => l10n.rare,
        'Muito raro' => l10n.veryRare,
        'Lendario' => l10n.legendary,
        _ => value,
      };
}

final languages = <Locale, (String, String)>{
  Locale('pt', 'BR'): ('🇧🇷', 'Português (Brasil)'),
  Locale('pt', 'PT'): ('🇵🇹', 'Português (Portugal)'),
  Locale('en'): ('🇺🇸', 'English'),
  Locale('es'): ('🇪🇸', 'Español'),
  Locale('fr'): ('🇫🇷', 'Français'),
  Locale('de'): ('🇩🇪', 'Deutsch'),
  Locale('it'): ('🇮🇹', 'Italiano'),
  Locale('ja'): ('🇯🇵', '日本語'),
  Locale('ko'): ('🇰🇷', '한국어'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'): ('🇨🇳', '简体中文'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'): ('🇹🇼', '繁體中文'),
  Locale('ru'): ('🇷🇺', 'Русский'),
  Locale('ar'): ('🇸🇦', 'العربية'),
  Locale('nl'): ('🇳🇱', 'Nederlands'),
  Locale('pl'): ('🇵🇱', 'Polski'),
};

Locale resolveLanguage(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final locale in preferred ?? const <Locale>[]) {
    final matches =
        supported.where((l) => l.languageCode == locale.languageCode);
    if (matches.isEmpty) continue;
    if (locale.languageCode == 'zh') {
      final script = locale.scriptCode ??
          (const {'TW', 'HK', 'MO'}.contains(locale.countryCode)
              ? 'Hant'
              : 'Hans');
      return matches.firstWhere((l) => l.scriptCode == script,
          orElse: () => matches.first);
    }
    if (locale.languageCode == 'pt') {
      return Locale('pt', locale.countryCode == 'PT' ? 'PT' : 'BR');
    }
    return matches.first;
  }
  return const Locale('en');
}

const languageKey = 'ui.language.v1';
final languageStore = Provider<SharedPreferences>(
    (_) => throw StateError('Preferences not loaded'));
final languagePreference = StateNotifierProvider<LanguageController, String?>(
    (ref) => LanguageController(ref.watch(languageStore)));

class LanguageController extends StateNotifier<String?> {
  LanguageController(this.store) : super(store.getString(languageKey));
  final SharedPreferences store;
  Future<void> select(Locale? value) async {
    final tag = value?.toLanguageTag() ?? 'system';
    if (!await store.setString(languageKey, tag)) {
      throw StateError('Preference not saved');
    }
    state = tag;
  }
}

Locale? localeFor(String? tag) =>
    languages.keys.where((l) => l.toLanguageTag() == tag).firstOrNull;
