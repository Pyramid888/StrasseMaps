import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:strasse/core/i18n/app_language.dart';
import 'package:strasse/core/i18n/translator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('toutes les langues disposent des clés de référence et de valeurs non vides', () async {
    const locales = [
      'ar', 'bn', 'de', 'en', 'es', 'hi', 'id', 'it', 'ja',
      'nl', 'pl', 'pt', 'ru', 'tr', 'ur', 'vi', 'zh',
    ];
    final reference = jsonDecode(
      await rootBundle.loadString('assets/i18n/en.json'),
    ) as Map<String, dynamic>;
    final placeholderPattern = RegExp(r'\{\d+\}');

    for (final locale in locales) {
      final dictionary = jsonDecode(
        await rootBundle.loadString('assets/i18n/$locale.json'),
      ) as Map<String, dynamic>;

      for (final entry in reference.entries) {
        expect(
          dictionary.containsKey(entry.key),
          isTrue,
          reason: 'La clé « ${entry.key} » manque dans $locale.',
        );
        final translated = dictionary[entry.key];
        expect(
          translated,
          isA<String>(),
          reason: 'La valeur de « ${entry.key} » doit être une chaîne dans $locale.',
        );
        expect(
          (translated as String).trim(),
          isNotEmpty,
          reason: 'La traduction de « ${entry.key} » est vide dans $locale.',
        );

        final sourcePlaceholders = placeholderPattern
            .allMatches(entry.key)
            .map((match) => match.group(0)!)
            .toSet();
        final translatedPlaceholders = placeholderPattern
            .allMatches(translated)
            .map((match) => match.group(0)!)
            .toSet();
        expect(
          sourcePlaceholders.containsAll(translatedPlaceholders),
          isTrue,
          reason: 'La traduction de « ${entry.key} » contient un paramètre inconnu dans $locale.',
        );
      }
    }
  });

  test('les six langues supplémentaires chargent bien leur traducteur', () async {
    const languages = [
      AppLanguage.vi,
      AppLanguage.hi,
      AppLanguage.bn,
      AppLanguage.ur,
      AppLanguage.id,
      AppLanguage.tr,
    ];

    for (final language in languages) {
      await Translator.load(language);
      expect(
        Translator.language,
        language,
        reason: 'Le dictionnaire ${language.code} doit être chargé, sans repli silencieux vers le français.',
      );
      expect(
        Translator.translate('Détails'),
        isNot('Détails'),
        reason: 'La clé « Détails » doit être traduite en ${language.code}.',
      );
      expect(
        Translator.translate('Lignes, arrêts et horaires ; zoomez pour les voir'),
        isNot('Lignes, arrêts et horaires ; zoomez pour les voir'),
        reason: 'Les couches de transport doivent être traduites en ${language.code}.',
      );
    }

    await Translator.load(AppLanguage.fr);
  });

  test('l’ourdou est déclaré de droite à gauche', () {
    expect(AppLanguage.ur.rtl, isTrue);
    expect(AppLanguage.ur.locale.languageCode, 'ur');
  });
}
