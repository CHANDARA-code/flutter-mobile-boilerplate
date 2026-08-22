import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/l10n/app_localizations_zh.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';

void main() {
  group('AppLocalizations zh support', () {
    test('zh is in supportedLocales', () {
      expect(
        AppLocalizations.supportedLocales,
        contains(const Locale('zh')),
      );
    });

    test('en is in supportedLocales', () {
      expect(
        AppLocalizations.supportedLocales,
        contains(const Locale('en')),
      );
    });

    test('km is in supportedLocales', () {
      expect(
        AppLocalizations.supportedLocales,
        contains(const Locale('km')),
      );
    });

    test('supportedLocales has exactly 3 entries', () {
      expect(AppLocalizations.supportedLocales.length, equals(3));
    });

    test('lookupAppLocalizations returns AppLocalizationsZh for zh', () {
      final result = lookupAppLocalizations(const Locale('zh'));
      expect(result, isA<AppLocalizationsZh>());
    });

    test('zh translations are non-empty strings', () {
      final zh = AppLocalizationsZh();
      expect(zh.appTitle, isNotEmpty);
      expect(zh.postsFeedTitle, isNotEmpty);
      expect(zh.refresh, isNotEmpty);
      expect(zh.cancel, isNotEmpty);
      expect(zh.save, isNotEmpty);
      expect(zh.delete, isNotEmpty);
    });

    test('zh byAuthor interpolates correctly', () {
      final zh = AppLocalizationsZh();
      expect(zh.byAuthor('张伟'), contains('张伟'));
    });

    test('zh noPostsFoundMatching interpolates correctly', () {
      final zh = AppLocalizationsZh();
      expect(zh.noPostsFoundMatching('Flutter'), contains('Flutter'));
    });

    test('zh postCreatedSuccess interpolates correctly', () {
      final zh = AppLocalizationsZh();
      expect(zh.postCreatedSuccess('我的帖子'), contains('我的帖子'));
    });

    test('delegate isSupported returns true for zh', () {
      const delegate = AppLocalizations.delegate;
      expect(delegate.isSupported(const Locale('zh')), isTrue);
    });

    test('delegate isSupported returns true for en and km', () {
      const delegate = AppLocalizations.delegate;
      expect(delegate.isSupported(const Locale('en')), isTrue);
      expect(delegate.isSupported(const Locale('km')), isTrue);
    });

    test('delegate isSupported returns false for unsupported locale', () {
      const delegate = AppLocalizations.delegate;
      expect(delegate.isSupported(const Locale('ja')), isFalse);
    });
  });

  group('LocaleViewModel', () {
    test('initial locale is en', () {
      final vm = LocaleViewModel();
      expect(vm.locale, const Locale('en'));
    });

    test('setLocale changes locale', () {
      final vm = LocaleViewModel();
      vm.setLocale(const Locale('km'));
      expect(vm.locale, const Locale('km'));
    });

    test('setLocale to same locale is a no-op', () {
      final vm = LocaleViewModel();
      var notified = 0;
      vm.addListener(() => notified++);
      vm.setLocale(const Locale('en'));
      expect(notified, equals(0));
    });

    test('setLocale notifies listeners on change', () {
      final vm = LocaleViewModel();
      var notified = 0;
      vm.addListener(() => notified++);
      vm.setLocale(const Locale('zh'));
      expect(notified, equals(1));
    });

    test('cycleLocale: en → km → zh → en', () {
      final vm = LocaleViewModel();
      expect(vm.locale.languageCode, 'en');
      vm.cycleLocale();
      expect(vm.locale.languageCode, 'km');
      vm.cycleLocale();
      expect(vm.locale.languageCode, 'zh');
      vm.cycleLocale();
      expect(vm.locale.languageCode, 'en');
    });

    test('currentLabel returns correct label for each locale', () {
      final vm = LocaleViewModel();
      expect(vm.currentLabel, 'EN');
      vm.setLocale(const Locale('km'));
      expect(vm.currentLabel, 'ខ្មែរ');
      vm.setLocale(const Locale('zh'));
      expect(vm.currentLabel, '中文');
    });
  });
}
