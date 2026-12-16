import "package:flutter/material.dart";
import "package:shared_preferences/shared_preferences.dart";

class LocaleProvider extends ChangeNotifier {
  static const _key = "locale";
  static const names = {"fr": "Français", "en": "English", "ar": "العربية"};

  Locale _locale = const Locale("fr");
  Locale get locale => _locale;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    if (code != null && names.containsKey(code)) {
      _locale = Locale(code);
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale l) async {
    _locale = l;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, l.languageCode);
  }
}