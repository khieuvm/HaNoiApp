import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kLocaleKey = 'app_locale';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('vi');

  Locale get locale => _locale;
  bool get isVi => _locale.languageCode == 'vi';
  String get languageCode => _locale.languageCode;

  /// Initialise from prefs; if first launch, use device language.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kLocaleKey);
    if (saved != null) {
      _locale = Locale(saved);
    } else {
      // First launch — detect device language
      final deviceLang = PlatformDispatcher.instance.locale.languageCode;
      _locale = deviceLang == 'vi' ? const Locale('vi') : const Locale('en');
      await prefs.setString(_kLocaleKey, _locale.languageCode);
    }
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocaleKey, locale.languageCode);
  }
}

/// Global singleton — created in main.dart before runApp.
final localeProvider = LocaleProvider();
