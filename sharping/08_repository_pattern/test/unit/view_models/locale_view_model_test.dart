import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';

void main() {
  group('LocaleViewModel Unit Tests', () {
    late LocaleViewModel viewModel;

    setUp(() {
      viewModel = LocaleViewModel();
    });

    test('defaults to English locale', () {
      expect(viewModel.locale, equals(const Locale('en')));
      expect(viewModel.currentLocale, equals(const Locale('en')));
      expect(viewModel.currentLanguageCode, equals('en'));
      expect(viewModel.isEnglish, isTrue);
      expect(viewModel.isKhmer, isFalse);
      expect(viewModel.isChinese, isFalse);
    });

    test('supportedLocales contains en, km, zh', () {
      expect(
        LocaleViewModel.supportedLocales,
        equals([
          const Locale('en'),
          const Locale('km'),
          const Locale('zh'),
        ]),
      );
      expect(viewModel.supportedLocalesList, equals(LocaleViewModel.supportedLocales));
    });

    test('setLocale changes locale to Khmer and notifies listeners', () {
      var notified = false;
      viewModel.addListener(() {
        notified = true;
      });

      viewModel.setLocale(const Locale('km'));

      expect(viewModel.locale, equals(const Locale('km')));
      expect(viewModel.currentLanguageCode, equals('km'));
      expect(viewModel.isEnglish, isFalse);
      expect(viewModel.isKhmer, isTrue);
      expect(viewModel.isChinese, isFalse);
      expect(notified, isTrue);
    });

    test('setLocale changes locale to Chinese and notifies listeners', () {
      var notified = false;
      viewModel.addListener(() {
        notified = true;
      });

      viewModel.setLocale(const Locale('zh'));

      expect(viewModel.locale, equals(const Locale('zh')));
      expect(viewModel.currentLanguageCode, equals('zh'));
      expect(viewModel.isEnglish, isFalse);
      expect(viewModel.isKhmer, isFalse);
      expect(viewModel.isChinese, isTrue);
      expect(notified, isTrue);
    });

    test('setLocale ignores same locale without extra notification', () {
      var notificationCount = 0;
      viewModel.addListener(() {
        notificationCount++;
      });

      viewModel.setLocale(const Locale('en'));
      expect(notificationCount, equals(0));
    });

    test('setLocale handles uppercase / mixed-case language codes', () {
      viewModel.setLocale(const Locale('KM'));
      expect(viewModel.locale, equals(const Locale('km')));
      expect(viewModel.isKhmer, isTrue);

      viewModel.setLocale(const Locale('ZH'));
      expect(viewModel.locale, equals(const Locale('zh')));
      expect(viewModel.isChinese, isTrue);
    });

    test('setLanguageCode sets locale properly', () {
      viewModel.setLanguageCode('km');
      expect(viewModel.locale, equals(const Locale('km')));
      expect(viewModel.isKhmer, isTrue);

      viewModel.setLanguageCode('zh');
      expect(viewModel.locale, equals(const Locale('zh')));
      expect(viewModel.isChinese, isTrue);

      viewModel.setLanguageCode('en');
      expect(viewModel.locale, equals(const Locale('en')));
      expect(viewModel.isEnglish, isTrue);
    });

    test('setLocale ignores unsupported locales', () {
      var notified = false;
      viewModel.addListener(() {
        notified = true;
      });

      viewModel.setLocale(const Locale('fr'));
      expect(viewModel.locale, equals(const Locale('en')));
      expect(notified, isFalse);
    });

    test('cycleLocale cycles en -> km -> zh -> en and notifies listeners', () {
      var notificationCount = 0;
      viewModel.addListener(() {
        notificationCount++;
      });

      expect(viewModel.locale, equals(const Locale('en')));

      viewModel.cycleLocale();
      expect(viewModel.locale, equals(const Locale('km')));
      expect(viewModel.isKhmer, isTrue);
      expect(notificationCount, equals(1));

      viewModel.cycleLocale();
      expect(viewModel.locale, equals(const Locale('zh')));
      expect(viewModel.isChinese, isTrue);
      expect(notificationCount, equals(2));

      viewModel.cycleLocale();
      expect(viewModel.locale, equals(const Locale('en')));
      expect(viewModel.isEnglish, isTrue);
      expect(notificationCount, equals(3));
    });
  });
}

