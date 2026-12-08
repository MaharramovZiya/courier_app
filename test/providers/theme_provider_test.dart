import 'package:courier_app/features/settings/data/settings_local_storage.dart';
import 'package:courier_app/features/settings/presentation/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ThemeProvider', () {
    test('defaults to ThemeMode.system and persists changes', () async {
      final provider = ThemeProvider();
      await provider.loadThemeMode();
      expect(provider.themeMode, ThemeMode.system);

      await provider.setThemeMode(ThemeMode.dark);
      expect(provider.themeMode, ThemeMode.dark);

      final reloaded = ThemeProvider();
      await reloaded.loadThemeMode();
      expect(reloaded.themeMode, ThemeMode.dark);
    });

    test('cycles through system -> light -> dark -> system', () async {
      final provider = ThemeProvider();
      await provider.loadThemeMode();
      expect(provider.themeMode, ThemeMode.system);

      await provider.cycleThemeMode();
      expect(provider.themeMode, ThemeMode.light);

      await provider.cycleThemeMode();
      expect(provider.themeMode, ThemeMode.dark);

      await provider.cycleThemeMode();
      expect(provider.themeMode, ThemeMode.system);
    });

    test('falls back to ThemeMode.system for corrupted stored value', () async {
      SharedPreferences.setMockInitialValues({
        SettingsLocalStorage.themeModeKey: 'invalid_theme_mode',
      });

      final provider = ThemeProvider();
      await provider.loadThemeMode();
      expect(provider.themeMode, ThemeMode.system);
    });
  });
}
