import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raregister/l10n/generated/app_localizations.dart';
import 'package:raregister/l10n/language_screen.dart';
import 'package:raregister/l10n/languages.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('resolves regional and script preferences before falling back', () {
    Locale resolve(List<Locale> p) => resolveLanguage(p, languages.keys);
    expect(resolve([const Locale('zh', 'HK')]).scriptCode, 'Hant');
    expect(resolve([const Locale('zh', 'CN')]).scriptCode, 'Hans');
    expect(resolve([const Locale('pt', 'PT')]).countryCode, 'PT');
    expect(
        resolve([const Locale('sv'), const Locale('fr')]), const Locale('fr'));
    expect(resolve([const Locale('sv')]), const Locale('en'));
  });

  test('all offered languages have equivalent nonempty catalogs', () {
    Map<String, dynamic> catalog(String id) =>
        jsonDecode(File('lib/l10n/app_$id.arb').readAsStringSync())
            as Map<String, dynamic>;
    final keys =
        catalog('en').keys.where((key) => !key.startsWith('@')).toSet();
    for (final locale in languages.keys) {
      final catalogForLocale = catalog(locale.toString());
      expect(catalogForLocale.keys.where((key) => !key.startsWith('@')).toSet(),
          keys,
          reason: locale.toString());
      for (final key in keys) {
        expect((catalogForLocale[key] as String).trim(), isNotEmpty,
            reason: '$locale:$key');
      }
    }
  });

  test('persist and restore manual selection or system', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await SharedPreferences.getInstance();
    final controller = LanguageController(store);
    expect(controller.state, isNull);
    await controller.select(const Locale('pt', 'PT'));
    expect(LanguageController(store).state, 'pt-PT');
    await controller.select(null);
    expect(LanguageController(store).state, 'system');
  });

  testWidgets(
      'language picker previews Arabic immediately and switches direction',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
        overrides: [languageStore.overrideWithValue(store)],
        child: MaterialApp(
          supportedLocales: languages.keys,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          locale: const Locale('en'),
          home: const LanguageScreen(),
        )));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('العربية'), 250);
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.text('تأكيد'))),
        TextDirection.rtl);
    expect(store.containsKey(languageKey), isFalse);
    expect(tester.takeException(), isNull);
  });
}
