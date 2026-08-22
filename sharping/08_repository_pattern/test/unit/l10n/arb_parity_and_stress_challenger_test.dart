import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/l10n/app_localizations_en.dart';
import 'package:repository_pattern/l10n/app_localizations_km.dart';
import 'package:repository_pattern/l10n/app_localizations_zh.dart';

void main() {
  group('Empirical Challenge: ARB Catalog Parity & 53 Keys Integrity', () {
    late Map<String, dynamic> enArb;
    late Map<String, dynamic> kmArb;
    late Map<String, dynamic> zhArb;

    setUpAll(() {
      final enContent = File('lib/l10n/app_en.arb').readAsStringSync();
      final kmContent = File('lib/l10n/app_km.arb').readAsStringSync();
      final zhContent = File('lib/l10n/app_zh.arb').readAsStringSync();

      enArb = jsonDecode(enContent) as Map<String, dynamic>;
      kmArb = jsonDecode(kmContent) as Map<String, dynamic>;
      zhArb = jsonDecode(zhContent) as Map<String, dynamic>;
    });

    test('1. Exact 53 translation keys match across EN, KM, and ZH ARB catalogs', () {
      final enKeys = enArb.keys.where((k) => !k.startsWith('@')).toSet();
      final kmKeys = kmArb.keys.where((k) => !k.startsWith('@')).toSet();
      final zhKeys = zhArb.keys.where((k) => !k.startsWith('@')).toSet();

      expect(enKeys.length, equals(53), reason: 'Expected exactly 53 translation keys in EN');
      expect(kmKeys.length, equals(53), reason: 'Expected exactly 53 translation keys in KM');
      expect(zhKeys.length, equals(53), reason: 'Expected exactly 53 translation keys in ZH');

      // Set equality
      expect(kmKeys, equals(enKeys), reason: 'KM ARB keys must strictly match EN ARB keys');
      expect(zhKeys, equals(enKeys), reason: 'ZH ARB keys must strictly match EN ARB keys');
    });

    test('2. Parameterized placeholders {query}, {author}, {date}, {title} match across all 3 locales', () {
      // noPostsFoundMatching
      expect(enArb['noPostsFoundMatching'], contains('{query}'));
      expect(kmArb['noPostsFoundMatching'], contains('{query}'));
      expect(zhArb['noPostsFoundMatching'], contains('{query}'));

      // byAuthor
      expect(enArb['byAuthor'], contains('{author}'));
      expect(kmArb['byAuthor'], contains('{author}'));
      expect(zhArb['byAuthor'], contains('{author}'));

      // createdDate
      expect(enArb['createdDate'], contains('{date}'));
      expect(kmArb['createdDate'], contains('{date}'));
      expect(zhArb['createdDate'], contains('{date}'));

      // postCreatedSuccess
      expect(enArb['postCreatedSuccess'], contains('{title}'));
      expect(kmArb['postCreatedSuccess'], contains('{title}'));
      expect(zhArb['postCreatedSuccess'], contains('{title}'));
    });

    test('3. AppLocalizations delegates and lookupAppLocalizations support en, km, zh', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final km = lookupAppLocalizations(const Locale('km'));
      final zh = lookupAppLocalizations(const Locale('zh'));

      expect(en, isA<AppLocalizationsEn>());
      expect(km, isA<AppLocalizationsKm>());
      expect(zh, isA<AppLocalizationsZh>());

      expect(en.localeName, equals('en'));
      expect(km.localeName, equals('km'));
      expect(zh.localeName, equals('zh'));
    });

    test('4. All 53 getters and methods produce non-empty, non-trivial localized outputs in EN, KM, and ZH', () {
      final en = AppLocalizationsEn();
      final km = AppLocalizationsKm();
      final zh = AppLocalizationsZh();

      final getters = <List<String>>[
        [en.appTitle, km.appTitle, zh.appTitle],
        [en.postsFeedTitle, km.postsFeedTitle, zh.postsFeedTitle],
        [en.postDetailTitle, km.postDetailTitle, zh.postDetailTitle],
        [en.refresh, km.refresh, zh.refresh],
        [en.searchHint, km.searchHint, zh.searchHint],
        [en.clearSearch, km.clearSearch, zh.clearSearch],
        [en.retry, km.retry, zh.retry],
        [en.tryAgain, km.tryAgain, zh.tryAgain],
        [en.createPost, km.createPost, zh.createPost],
        [en.newPost, km.newPost, zh.newPost],
        [en.createPostTitle, km.createPostTitle, zh.createPostTitle],
        [en.noPostsAvailable, km.noPostsAvailable, zh.noPostsAvailable],
        [en.noPostsFound, km.noPostsFound, zh.noPostsFound],
        [en.noPostsFoundMatching('xyz'), km.noPostsFoundMatching('xyz'), zh.noPostsFoundMatching('xyz')],
        [en.byAuthor('Alice'), km.byAuthor('Alice'), zh.byAuthor('Alice')],
        [en.anonymous, km.anonymous, zh.anonymous],
        [en.createdDate('2026-08-22'), km.createdDate('2026-08-22'), zh.createdDate('2026-08-22')],
        [en.deletePostTitle, km.deletePostTitle, zh.deletePostTitle],
        [en.deletePostConfirm, km.deletePostConfirm, zh.deletePostConfirm],
        [en.cancel, km.cancel, zh.cancel],
        [en.save, km.save, zh.save],
        [en.delete, km.delete, zh.delete],
        [en.publish, km.publish, zh.publish],
        [en.publishPost, km.publishPost, zh.publishPost],
        [en.createFirstPost, km.createFirstPost, zh.createFirstPost],
        [en.titleFieldLabel, km.titleFieldLabel, zh.titleFieldLabel],
        [en.titleFieldHint, km.titleFieldHint, zh.titleFieldHint],
        [en.authorFieldLabel, km.authorFieldLabel, zh.authorFieldLabel],
        [en.authorFieldHint, km.authorFieldHint, zh.authorFieldHint],
        [en.contentFieldLabel, km.contentFieldLabel, zh.contentFieldLabel],
        [en.contentFieldHint, km.contentFieldHint, zh.contentFieldHint],
        [en.validationError, km.validationError, zh.validationError],
        [en.postCreatedSuccess('Title'), km.postCreatedSuccess('Title'), zh.postCreatedSuccess('Title')],
        [en.postDeletedSuccess, km.postDeletedSuccess, zh.postDeletedSuccess],
        [en.errorLoadingPosts, km.errorLoadingPosts, zh.errorLoadingPosts],
        [en.somethingWentWrong, km.somethingWentWrong, zh.somethingWentWrong],
        [en.toggleTheme, km.toggleTheme, zh.toggleTheme],
        [en.clearCache, km.clearCache, zh.clearCache],
        [en.cacheClearedSuccess, km.cacheClearedSuccess, zh.cacheClearedSuccess],
        [en.onlineStatus, km.onlineStatus, zh.onlineStatus],
        [en.offlineStatus, km.offlineStatus, zh.offlineStatus],
        [en.onlineDescription, km.onlineDescription, zh.onlineDescription],
        [en.offlineDescription, km.offlineDescription, zh.offlineDescription],
        [en.loginTitle, km.loginTitle, zh.loginTitle],
        [en.loginButton, km.loginButton, zh.loginButton],
        [en.emailLabel, km.emailLabel, zh.emailLabel],
        [en.passwordLabel, km.passwordLabel, zh.passwordLabel],
        [en.profileTitle, km.profileTitle, zh.profileTitle],
        [en.logout, km.logout, zh.logout],
        [en.moduleIsolationStatus, km.moduleIsolationStatus, zh.moduleIsolationStatus],
        [en.moduleIsolationSubtitle, km.moduleIsolationSubtitle, zh.moduleIsolationSubtitle],
        [en.loadedModules, km.loadedModules, zh.loadedModules],
        [en.loadedModulesList, km.loadedModulesList, zh.loadedModulesList],
      ];

      expect(getters.length, equals(53));

      for (int i = 0; i < getters.length; i++) {
        final tuple = getters[i];
        final enVal = tuple[0];
        final kmVal = tuple[1];
        final zhVal = tuple[2];

        expect(enVal.trim().isNotEmpty, isTrue, reason: 'Key index $i in EN must not be empty');
        expect(kmVal.trim().isNotEmpty, isTrue, reason: 'Key index $i in KM must not be empty');
        expect(zhVal.trim().isNotEmpty, isTrue, reason: 'Key index $i in ZH must not be empty');
      }
    });

    test('5. Chinese and Khmer scripts exhibit authentic Unicode ranges', () {
      final km = AppLocalizationsKm();
      final zh = AppLocalizationsZh();

      // Check Khmer characters in km strings (Unicode range \u1780 - \u17FF)
      final khmerRegex = RegExp(r'[\u1780-\u17FF]');
      expect(khmerRegex.hasMatch(km.postsFeedTitle), isTrue);
      expect(khmerRegex.hasMatch(km.newPost), isTrue);
      expect(khmerRegex.hasMatch(km.validationError), isTrue);

      // Check CJK characters in zh strings (Unicode range \u4E00 - \u9FFF)
      final cjkRegex = RegExp(r'[\u4E00-\u9FFF]');
      expect(cjkRegex.hasMatch(zh.postsFeedTitle), isTrue);
      expect(cjkRegex.hasMatch(zh.newPost), isTrue);
      expect(cjkRegex.hasMatch(zh.validationError), isTrue);
    });
  });
}
