import 'package:shared_preferences/shared_preferences.dart';

/// Local key-value persistence for app-wide user settings (theme & locale).
class SettingsLocalStorage {
  SettingsLocalStorage({Future<SharedPreferences>? preferences})
    : _preferencesFuture = preferences ?? SharedPreferences.getInstance();

  static const String themeModeKey = 'courier_app_theme_mode_v1';
  static const String localeKey = 'courier_app_locale_v1';

  final Future<SharedPreferences> _preferencesFuture;

  Future<String?> readString(String key) async {
    final prefs = await _preferencesFuture;
    return prefs.getString(key);
  }

  Future<void> writeString(String key, String value) async {
    final prefs = await _preferencesFuture;
    await prefs.setString(key, value);
  }
}
