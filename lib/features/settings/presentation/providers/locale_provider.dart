import 'package:flutter/material.dart';

import '../../data/settings_local_storage.dart';

/// State holder managing and persisting the active UI [Locale] (`en` / `az`).
class LocaleProvider extends ChangeNotifier {
  LocaleProvider({SettingsLocalStorage? storage})
    : _storage = storage ?? SettingsLocalStorage();

  static const Locale defaultLocale = Locale('en');
  static const List<String> supportedLanguageCodes = ['en', 'az'];

  final SettingsLocalStorage _storage;

  Locale _locale = defaultLocale;
  bool _disposed = false;

  Locale get locale => _locale;

  void _safeNotifyListeners() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadLocale() async {
    try {
      final saved = await _storage.readString(SettingsLocalStorage.localeKey);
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
      await _storage.writeString(
        SettingsLocalStorage.localeKey,
        normalized.languageCode,
      );
    } catch (_) {
      // Retain in-memory locale if persistence is unavailable.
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
