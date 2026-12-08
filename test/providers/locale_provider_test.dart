import 'package:courier_app/features/settings/data/settings_local_storage.dart';
import 'package:courier_app/features/settings/presentation/providers/locale_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocaleProvider', () {
    test('defaults to en and persists locale changes', () async {
      final provider = LocaleProvider();
      await provider.loadLocale();
      expect(provider.locale, const Locale('en'));

      await provider.setLocale(const Locale('az'));
      expect(provider.locale, const Locale('az'));

      final reloaded = LocaleProvider();
      await reloaded.loadLocale();
      expect(reloaded.locale, const Locale('az'));
    });

    test('toggles cleanly between en and az', () async {
      final provider = LocaleProvider();
      await provider.loadLocale();
      expect(provider.locale, const Locale('en'));

      await provider.toggleLocale();
      expect(provider.locale, const Locale('az'));

      await provider.toggleLocale();
      expect(provider.locale, const Locale('en'));
    });

    test('falls back to en for unsupported or corrupted stored code', () async {
      SharedPreferences.setMockInitialValues({
        SettingsLocalStorage.localeKey: 'xx_invalid',
      });

      final provider = LocaleProvider();
      await provider.loadLocale();
      expect(provider.locale, const Locale('en'));
    });
  });
}
