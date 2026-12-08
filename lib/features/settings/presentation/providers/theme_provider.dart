import 'package:flutter/material.dart';

import '../../data/settings_local_storage.dart';

/// State holder managing and persisting the application's [ThemeMode].
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({SettingsLocalStorage? storage})
    : _storage = storage ?? SettingsLocalStorage();

  final SettingsLocalStorage _storage;

  ThemeMode _themeMode = ThemeMode.system;
  bool _disposed = false;

  ThemeMode get themeMode => _themeMode;

  String get themeModeLabel {
    switch (_themeMode) {
      case ThemeMode.system:
        return 'System Theme';
      case ThemeMode.light:
        return 'Light Theme';
      case ThemeMode.dark:
        return 'Dark Theme';
    }
  }

  IconData get themeModeIcon {
    switch (_themeMode) {
      case ThemeMode.system:
        return Icons.brightness_auto_rounded;
      case ThemeMode.light:
        return Icons.light_mode_rounded;
      case ThemeMode.dark:
        return Icons.dark_mode_rounded;
    }
  }

  void _safeNotifyListeners() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadThemeMode() async {
    try {
      final saved = await _storage.readString(
        SettingsLocalStorage.themeModeKey,
      );
      _themeMode = _parseThemeMode(saved);
    } catch (_) {
      _themeMode = ThemeMode.system;
    }
    _safeNotifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _safeNotifyListeners();

    try {
      await _storage.writeString(SettingsLocalStorage.themeModeKey, mode.name);
    } catch (_) {
      // Retain in-memory theme if persistence is unavailable.
    }
  }

  Future<void> cycleThemeMode() async {
    final nextMode = switch (_themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    await setThemeMode(nextMode);
  }

  ThemeMode _parseThemeMode(String? value) {
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }
}
