import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and manages the application's [ThemeMode] via [SharedPreferences].
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({Future<SharedPreferences>? preferences})
    : _preferencesFuture = preferences ?? SharedPreferences.getInstance();

  static const String storageKey = 'courier_app_theme_mode_v1';

  final Future<SharedPreferences> _preferencesFuture;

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
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadThemeMode() async {
    try {
      final prefs = await _preferencesFuture;
      final saved = prefs.getString(storageKey);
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
      final prefs = await _preferencesFuture;
      await prefs.setString(storageKey, mode.name);
    } catch (_) {
      // Keep the in-memory theme even if persistence fails.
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
