import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

// Language Provider
final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier();
});

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(AppConstants.defaultLocale) {
    _loadLocale();
  }

  Locale _resolveLocale(String languageCode) {
    return AppConstants.supportedLocales.firstWhere(
      (locale) => locale.languageCode == languageCode,
      orElse: () => AppConstants.defaultLocale,
    );
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(AppConstants.languageCacheKey);
    
    if (languageCode != null && languageCode.isNotEmpty) {
      // Use saved language
      state = _resolveLocale(languageCode);
    } else {
      // First time launch - detect device language
      final deviceLocale = PlatformDispatcher.instance.locale;
      final supportedCodes = AppConstants.supportedLocales.map((l) => l.languageCode).toList();
      
      // Check if device language is supported
      if (supportedCodes.contains(deviceLocale.languageCode)) {
        state = _resolveLocale(deviceLocale.languageCode);
        await prefs.setString(AppConstants.languageCacheKey, deviceLocale.languageCode);
      } else {
        // Default to Arabic if device language not supported
        state = AppConstants.defaultLocale;
        await prefs.setString(AppConstants.languageCacheKey, 'ar');
      }
    }
  }

  Future<void> setLocale(Locale locale) async {
    final resolvedLocale = _resolveLocale(locale.languageCode);
    state = resolvedLocale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.languageCacheKey, resolvedLocale.languageCode);
  }

  void toggleLanguage() {
    // Cycle through all supported languages
    final locales = AppConstants.supportedLocales;
    final currentIndex = locales.indexWhere((locale) => locale.languageCode == state.languageCode);
    final nextIndex = (currentIndex + 1) % locales.length;
    setLocale(locales[nextIndex]);
  }

  bool get isArabic => state.languageCode == 'ar';
  bool get isEnglish => state.languageCode == 'en';
  bool get isUrdu => state.languageCode == 'ur';
}

