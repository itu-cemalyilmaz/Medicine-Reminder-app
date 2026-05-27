import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends ChangeNotifier {
  LocaleController._();

  static final LocaleController _instance = LocaleController._();

  factory LocaleController() => _instance;

  static const _prefsKey = 'locale_code';

  Locale? _locale;
  bool _initialized = false;

  Locale? get locale => _locale;

  bool get usesSystemLocale => _locale == null;

  Future<void> load() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_prefsKey);
    if (code != null && code.isNotEmpty) {
      _locale = Locale(code);
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> setLocale(Locale? locale) async {
    if (_locale == locale || (_locale?.languageCode == locale?.languageCode)) {
      return;
    }
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (locale == null) {
      await prefs.remove(_prefsKey);
    } else {
      await prefs.setString(_prefsKey, locale.languageCode);
    }
  }

  Future<void> toggleLocale() async {
    if (_locale == null) {
      await setLocale(const Locale('tr'));
    } else if (_locale?.languageCode == 'tr') {
      await setLocale(const Locale('en'));
    } else {
      await setLocale(null);
    }
  }
}
