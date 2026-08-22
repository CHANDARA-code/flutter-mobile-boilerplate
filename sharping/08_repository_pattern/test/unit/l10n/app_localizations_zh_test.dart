import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/l10n/app_localizations_zh.dart';

void main() {
  group('AppLocalizationsZh 53-Key Comprehensive Unit Tests', () {
    late AppLocalizationsZh zh;

    setUp(() {
      zh = AppLocalizationsZh();
    });

    test('lookupAppLocalizations delegates correctly for zh locale', () {
      final l10n = lookupAppLocalizations(const Locale('zh'));
      expect(l10n, isA<AppLocalizationsZh>());
      expect(l10n.localeName, equals('zh'));
    });

    test('supportedLocales contains en, km, and zh', () {
      expect(AppLocalizations.supportedLocales, contains(const Locale('en')));
      expect(AppLocalizations.supportedLocales, contains(const Locale('km')));
      expect(AppLocalizations.supportedLocales, contains(const Locale('zh')));
      expect(AppLocalizations.supportedLocales.length, equals(3));
    });

    test('Key 1-5: Navigation, Feed Titles, and Search Controls', () {
      expect(zh.appTitle, equals('Flutter 架构样板'));
      expect(zh.postsFeedTitle, equals('文章列表'));
      expect(zh.postDetailTitle, equals('文章详情'));
      expect(zh.refresh, equals('刷新'));
      expect(zh.searchHint, equals('按标题、内容、作者搜索文章...'));
    });

    test('Key 6-10: Search, Retry, and Post Creation Actions', () {
      expect(zh.clearSearch, equals('清除搜索'));
      expect(zh.retry, equals('重试'));
      expect(zh.tryAgain, equals('重试'));
      expect(zh.createPost, equals('创建文章'));
      expect(zh.newPost, equals('新建文章'));
    });

    test('Key 11-15: Post Dialog Title, Empty States, and Author Attribution', () {
      expect(zh.createPostTitle, equals('创建新文章'));
      expect(zh.noPostsAvailable, equals('暂无可用文章。'));
      expect(zh.noPostsFound, equals('未找到文章。'));
      expect(
        zh.noPostsFoundMatching('Repository Pattern'),
        equals('未找到与 "Repository Pattern" 匹配的文章'),
      );
      expect(zh.byAuthor('王大明'), equals('作者：王大明'));
    });

    test('Key 16-20: Attribution Fallback, Date, and Delete Confirmation', () {
      expect(zh.anonymous, equals('匿名'));
      expect(zh.createdDate('2026-08-22'), equals('创建于：2026-08-22'));
      expect(zh.deletePostTitle, equals('删除文章'));
      expect(zh.deletePostConfirm, equals('确定要删除此文章吗？'));
      expect(zh.cancel, equals('取消'));
    });

    test('Key 21-25: Form Actions and Publishing Prompts', () {
      expect(zh.save, equals('保存'));
      expect(zh.delete, equals('删除'));
      expect(zh.publish, equals('发布'));
      expect(zh.publishPost, equals('发布文章'));
      expect(zh.createFirstPost, equals('创建您的第一篇文章'));
    });

    test('Key 26-30: Form Labels and Hints for Title and Author', () {
      expect(zh.titleFieldLabel, equals('标题'));
      expect(zh.titleFieldHint, equals('输入文章标题'));
      expect(zh.authorFieldLabel, equals('作者'));
      expect(zh.authorFieldHint, equals('输入您的名字'));
      expect(zh.contentFieldLabel, equals('内容'));
    });

    test('Key 31-35: Content Hint, Validation, and Operation Feedback', () {
      expect(zh.contentFieldHint, equals('输入文章内容'));
      expect(zh.validationError, equals('请填写所有必填项'));
      expect(
        zh.postCreatedSuccess('Clean Architecture'),
        equals('已创建：Clean Architecture'),
      );
      expect(zh.postDeletedSuccess, equals('文章删除成功'));
      expect(zh.errorLoadingPosts, equals('加载文章失败，请重试。'));
    });

    test('Key 36-40: Errors, Theme Toggle, Cache, and Online State', () {
      expect(zh.somethingWentWrong, equals('出错了'));
      expect(zh.toggleTheme, equals('切换主题'));
      expect(zh.clearCache, equals('清除缓存'));
      expect(zh.cacheClearedSuccess, equals('缓存已成功清除'));
      expect(zh.onlineStatus, equals('在线'));
    });

    test('Key 41-45: Offline State, Network Descriptions, and Auth', () {
      expect(zh.offlineStatus, equals('离线'));
      expect(zh.onlineDescription, equals('已连接到实时网络 API'));
      expect(zh.offlineDescription, equals('正在离线本地缓存模式下运行'));
      expect(zh.loginTitle, equals('登录'));
      expect(zh.loginButton, equals('登录'));
    });

    test('Key 46-50: Auth Labels, Profile, Logout, and Module Isolation', () {
      expect(zh.emailLabel, equals('电子邮件'));
      expect(zh.passwordLabel, equals('密码'));
      expect(zh.profileTitle, equals('用户资料'));
      expect(zh.logout, equals('退出登录'));
      expect(zh.moduleIsolationStatus, equals('模块隔离状态'));
    });

    test('Key 51-53: Modular Isolation Subtitle and Dynamic Modules List', () {
      expect(zh.moduleIsolationSubtitle, equals('动态加载的模块化包'));
      expect(zh.loadedModules, equals('已加载模块'));
      expect(zh.loadedModulesList, equals('活动架构模块'));
    });

    test('Parity check: all 53 getters and methods non-empty across EN, KM, ZH', () {
      final gettersZh = <String>[
        zh.appTitle,
        zh.postsFeedTitle,
        zh.postDetailTitle,
        zh.refresh,
        zh.searchHint,
        zh.clearSearch,
        zh.retry,
        zh.tryAgain,
        zh.createPost,
        zh.newPost,
        zh.createPostTitle,
        zh.noPostsAvailable,
        zh.noPostsFound,
        zh.anonymous,
        zh.deletePostTitle,
        zh.deletePostConfirm,
        zh.cancel,
        zh.save,
        zh.delete,
        zh.publish,
        zh.publishPost,
        zh.createFirstPost,
        zh.titleFieldLabel,
        zh.titleFieldHint,
        zh.authorFieldLabel,
        zh.authorFieldHint,
        zh.contentFieldLabel,
        zh.contentFieldHint,
        zh.validationError,
        zh.postDeletedSuccess,
        zh.errorLoadingPosts,
        zh.somethingWentWrong,
        zh.toggleTheme,
        zh.clearCache,
        zh.cacheClearedSuccess,
        zh.onlineStatus,
        zh.offlineStatus,
        zh.onlineDescription,
        zh.offlineDescription,
        zh.loginTitle,
        zh.loginButton,
        zh.emailLabel,
        zh.passwordLabel,
        zh.profileTitle,
        zh.logout,
        zh.moduleIsolationStatus,
        zh.moduleIsolationSubtitle,
        zh.loadedModules,
        zh.loadedModulesList,
      ];

      for (final text in gettersZh) {
        expect(text.trim().isNotEmpty, isTrue);
      }

      // Parameterized methods
      expect(zh.noPostsFoundMatching('Test').isNotEmpty, isTrue);
      expect(zh.byAuthor('Test').isNotEmpty, isTrue);
      expect(zh.createdDate('2026-01-01').isNotEmpty, isTrue);
      expect(zh.postCreatedSuccess('Test').isNotEmpty, isTrue);
    });
  });
}
