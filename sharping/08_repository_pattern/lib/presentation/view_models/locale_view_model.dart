import 'package:flutter/material.dart';

/// Manages the active app locale (EN / KM / ZH) across the whole app.
///
/// Register via [ChangeNotifierProvider] in [RepositoryApp].
/// Consume with [Provider.of<LocaleViewModel>] or [Consumer<LocaleViewModel>].
class LocaleViewModel extends ChangeNotifier {
  Locale _locale = const Locale('en');

  /// Currently active locale.
  Locale get locale => _locale;

  /// Switch to a new locale and notify all listeners.
  void setLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
  }

  /// Convenience: cycle EN → KM → ZH → EN.
  void cycleLocale() {
    if (_locale.languageCode == 'en') {
      setLocale(const Locale('km'));
    } else if (_locale.languageCode == 'km') {
      setLocale(const Locale('zh'));
    } else {
      setLocale(const Locale('en'));
    }
  }

  /// Language label for the current locale (used in app-bar buttons).
  String get currentLabel {
    switch (_locale.languageCode) {
      case 'km':
        return 'ខ្មែរ';
      case 'zh':
        return '中文';
      default:
        return 'EN';
    }
  }
}
