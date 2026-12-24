import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The two choices that apply to the whole app: interface language and colour
/// scheme. Both default to "follow the phone", so a student who never opens
/// Settings still gets Arabic and dark mode if that is how their phone is set.
class AppSettings extends ChangeNotifier {
  AppSettings._();

  static final AppSettings instance = AppSettings._();

  static const String _localeKey = 'app.locale';
  static const String _themeKey = 'app.themeMode';

  Locale? _locale;
  ThemeMode _themeMode = ThemeMode.system;

  /// `null` means "follow the phone's language".
  Locale? get locale => _locale;

  ThemeMode get themeMode => _themeMode;

  /// Read the saved choices. Called once from `main` before the first frame.
  Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? language = prefs.getString(_localeKey);
    _locale = (language == null || language.isEmpty) ? null : Locale(language);
    _themeMode = _themeModeFromName(prefs.getString(_themeKey));
    notifyListeners();
  }

  /// `null` puts the app back on the phone's language.
  Future<void> setLocale(Locale? locale) async {
    if (_locale?.languageCode == locale?.languageCode) return;
    _locale = locale;
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (locale == null) {
      await prefs.remove(_localeKey);
    } else {
      await prefs.setString(_localeKey, locale.languageCode);
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }

  static ThemeMode _themeModeFromName(String? name) {
    switch (name) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
