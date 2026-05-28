import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('zh', 'CN');

  Locale get locale => _locale;

  LocaleProvider() {
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString('language_code');
      final countryCode = prefs.getString('country_code');

      if (languageCode != null) {
        _locale = Locale(languageCode, countryCode ?? '');
        debugPrint('🌐 Loaded saved locale: ${_locale.languageCode}_${_locale.countryCode}');
        notifyListeners();
      } else {
        debugPrint('🌐 No saved locale, using default: ${_locale.languageCode}_${_locale.countryCode}');
      }
    } catch (e) {
      debugPrint('❌ Failed to load saved locale: $e');
      // Continue with default locale
    }
  }

  Future<void> setLocale(Locale locale) async {
    debugPrint('🌐 setLocale called with: ${locale.languageCode}_${locale.countryCode}');
    debugPrint('🌐 Current locale: ${_locale.languageCode}_${_locale.countryCode}');

    // 比较语言代码和国家代码
    if (_locale.languageCode == locale.languageCode &&
        _locale.countryCode == locale.countryCode) {
      debugPrint('🌐 Locale unchanged, skipping update');
      return;
    }

    debugPrint('🌐 Updating locale and notifying listeners');
    _locale = locale;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language_code', locale.languageCode);
      await prefs.setString('country_code', locale.countryCode ?? '');
      debugPrint('✅ Locale saved: ${locale.languageCode}_${locale.countryCode}');
    } catch (e) {
      debugPrint('❌ Failed to save locale: $e');
    }
  }
}
