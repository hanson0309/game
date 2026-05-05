import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xiuxian/providers/locale_provider.dart';

void main() {
  group('LocaleProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('initializes with Chinese locale by default', () {
      final provider = LocaleProvider();
      expect(provider.locale, equals(const Locale('zh', 'CN')));
    });

    test('setLocale updates locale and persists to storage', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = LocaleProvider();

      await provider.setLocale(const Locale('en', 'US'));

      expect(provider.locale, equals(const Locale('en', 'US')));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('language_code'), equals('en'));
      expect(prefs.getString('country_code'), equals('US'));
    });

    test('loads saved locale from storage on init', () async {
      SharedPreferences.setMockInitialValues({
        'language_code': 'en',
        'country_code': 'US',
      });

      final provider = LocaleProvider();
      await Future.delayed(const Duration(milliseconds: 100));

      expect(provider.locale, equals(const Locale('en', 'US')));
    });
  });
}
