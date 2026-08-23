import 'package:flutter/material.dart';

/// ViewModel managing application locale state dynamically across EN, KM, and ZH.
class LocaleViewModel extends ChangeNotifier {
  Locale _locale = const Locale('en');

  /// Supported locales for the enterprise application.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('km'),
    Locale('zh'),
  ];

  /// Current active locale.
  Locale get locale => _locale;

  /// Alias for current active locale.
  Locale get currentLocale => _locale;

  /// Current active language code (e.g. 'en', 'km', 'zh').
  String get currentLanguageCode => _locale.languageCode;

  /// Supported locales list.
  List<Locale> get supportedLocalesList => supportedLocales;

  /// Convenience helpers for active locale checks.
  bool get isEnglish => _locale.languageCode == 'en';
  bool get isKhmer => _locale.languageCode == 'km';
  bool get isChinese => _locale.languageCode == 'zh';

  /// Updates the application locale if supported and notifies listeners.
  void setLocale(Locale newLocale) {
    final code = newLocale.languageCode.toLowerCase();
    if (_locale.languageCode == code) return;

    final isSupported = supportedLocales.any(
      (loc) => loc.languageCode == code,
    );

    if (isSupported) {
      _locale = Locale(code);
      notifyListeners();
    }
  }

  /// Sets locale by ISO 639-1 language code string ('en', 'km', 'zh').
  void setLanguageCode(String languageCode) {
    setLocale(Locale(languageCode));
  }

  /// Cycles sequentially through supported locales (EN -> KM -> ZH -> EN).
  void cycleLocale() {
    final currentIndex = supportedLocales.indexWhere(
      (loc) => loc.languageCode == _locale.languageCode,
    );
    final nextIndex = (currentIndex + 1) % supportedLocales.length;
    setLocale(supportedLocales[nextIndex]);
  }
}

