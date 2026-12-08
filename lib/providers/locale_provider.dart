import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and manages the active UI [Locale] (`en` / `az`).
class LocaleProvider extends ChangeNotifier {
  LocaleProvider({Future<SharedPreferences>? preferences})
    : _preferencesFuture = preferences ?? SharedPreferences.getInstance();

  static const String storageKey = 'courier_app_locale_v1';
  static const Locale defaultLocale = Locale('en');
  static const List<String> supportedLanguageCodes = ['en', 'az'];

  final Future<SharedPreferences> _preferencesFuture;

  Locale _locale = defaultLocale;
  bool _disposed = false;

  Locale get locale => _locale;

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

  Future<void> loadLocale() async {
    try {
      final prefs = await _preferencesFuture;
      final saved = prefs.getString(storageKey);
      _locale = _parseLocale(saved);
    } catch (_) {
      _locale = defaultLocale;
    }
    _safeNotifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    final normalized = _parseLocale(locale.languageCode);
    if (_locale == normalized) return;

    _locale = normalized;
    _safeNotifyListeners();

    try {
      final prefs = await _preferencesFuture;
      await prefs.setString(storageKey, normalized.languageCode);
    } catch (_) {
      // Keep in-memory locale even if persistence fails.
    }
  }

  Future<void> toggleLocale() async {
    final next = _locale.languageCode == 'en'
        ? const Locale('az')
        : const Locale('en');
    await setLocale(next);
  }

  Locale _parseLocale(String? code) {
    if (code != null && supportedLanguageCodes.contains(code)) {
      return Locale(code);
    }
    return defaultLocale;
  }
}
