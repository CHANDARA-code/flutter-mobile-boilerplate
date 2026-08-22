import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/tokens/app_typography.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/l10n/app_localizations_zh.dart';

void main() {
  group('Chinese Localization (ZH) Unit Tests', () {
    test('lookupAppLocalizations returns AppLocalizationsZh for Chinese locale', () {
      final zhL10n = lookupAppLocalizations(const Locale('zh'));
      expect(zhL10n, isA<AppLocalizationsZh>());
      expect(zhL10n.localeName, equals('zh'));
    });

    test('AppLocalizations.supportedLocales contains Locale("zh")', () {
      expect(
        AppLocalizations.supportedLocales.any((loc) => loc.languageCode == 'zh'),
        isTrue,
      );
    });

    test('AppLocalizationsZh provides accurate Chinese translations for all keys', () {
      final zh = AppLocalizationsZh();

      // Navigation & Titles
      expect(zh.appTitle, equals('Flutter 架构样板'));
      expect(zh.postsFeedTitle, equals('文章列表'));
      expect(zh.postDetailTitle, equals('文章详情'));

      // Actions & Buttons
      expect(zh.refresh, equals('刷新'));
      expect(zh.searchHint, equals('按标题、内容、作者搜索文章...'));
      expect(zh.clearSearch, equals('清除搜索'));
      expect(zh.retry, equals('重试'));
      expect(zh.tryAgain, equals('重试'));
      expect(zh.createPost, equals('创建文章'));
      expect(zh.newPost, equals('新建文章'));
      expect(zh.createPostTitle, equals('创建新文章'));
      expect(zh.cancel, equals('取消'));
      expect(zh.save, equals('保存'));
      expect(zh.delete, equals('删除'));
      expect(zh.publish, equals('发布'));
      expect(zh.publishPost, equals('发布文章'));
      expect(zh.createFirstPost, equals('创建您的第一篇文章'));
      expect(zh.toggleTheme, equals('切换主题'));
      expect(zh.clearCache, equals('清除缓存'));
      expect(zh.logout, equals('退出登录'));
      expect(zh.loginButton, equals('登录'));

      // Feed States & Attribution
      expect(zh.noPostsAvailable, equals('暂无可用文章。'));
      expect(zh.noPostsFound, equals('未找到文章。'));
      expect(zh.noPostsFoundMatching('Architecture'), equals('未找到与 "Architecture" 匹配的文章'));
      expect(zh.byAuthor('张伟'), equals('作者：张伟'));
      expect(zh.anonymous, equals('匿名'));
      expect(zh.createdDate('2026-08-22'), equals('创建于：2026-08-22'));

      // Dialogs & Deletion
      expect(zh.deletePostTitle, equals('删除文章'));
      expect(zh.deletePostConfirm, equals('确定要删除此文章吗？'));

      // Form Field Labels & Hints
      expect(zh.titleFieldLabel, equals('标题'));
      expect(zh.titleFieldHint, equals('输入文章标题'));
      expect(zh.authorFieldLabel, equals('作者'));
      expect(zh.authorFieldHint, equals('输入您的名字'));
      expect(zh.contentFieldLabel, equals('内容'));
      expect(zh.contentFieldHint, equals('输入文章内容'));
      expect(zh.validationError, equals('请填写所有必填项'));
      expect(zh.emailLabel, equals('电子邮件'));
      expect(zh.passwordLabel, equals('密码'));

      // Status Banners & Messages
      expect(zh.postCreatedSuccess('Enterprise Boilerplate'), equals('已创建：Enterprise Boilerplate'));
      expect(zh.postDeletedSuccess, equals('文章删除成功'));
      expect(zh.errorLoadingPosts, equals('加载文章失败，请重试。'));
      expect(zh.somethingWentWrong, equals('出错了'));
      expect(zh.cacheClearedSuccess, equals('缓存已成功清除'));
      expect(zh.onlineStatus, equals('在线'));
      expect(zh.offlineStatus, equals('离线'));
      expect(zh.onlineDescription, equals('已连接到实时网络 API'));
      expect(zh.offlineDescription, equals('正在离线本地缓存模式下运行'));

      // Auth & Profile & Modular
      expect(zh.loginTitle, equals('登录'));
      expect(zh.profileTitle, equals('用户资料'));
      expect(zh.moduleIsolationStatus, equals('模块隔离状态'));
      expect(zh.moduleIsolationSubtitle, equals('动态加载的模块化包'));
      expect(zh.loadedModules, equals('已加载模块'));
      expect(zh.loadedModulesList, equals('活动架构模块'));
    });

    test('Chinese typography data enforces CJK invariants with NotoSansSC', () {
      final zhTypography = AppTypography.forLocale(const Locale('zh', 'CN'));

      expect(zhTypography.fontFamily, equals('NotoSansSC'));
      expect(zhTypography.fontFamilyFallback.first, equals('NotoSansSC'));
      expect(zhTypography.fontFamilyFallback, contains('Inter'));
      expect(zhTypography.fontFamilyFallback, contains('KantumruyPro'));

      final styles = <String, TextStyle>{
        'displayLarge': zhTypography.displayLarge,
        'titleLarge': zhTypography.titleLarge,
        'titleMedium': zhTypography.titleMedium,
        'bodyLarge': zhTypography.bodyLarge,
        'bodyMedium': zhTypography.bodyMedium,
        'bodySmall': zhTypography.bodySmall,
      };

      for (final entry in styles.entries) {
        final style = entry.value;
        expect(
          style.letterSpacing,
          equals(0.0),
          reason: '${entry.key} letterSpacing must be exactly 0.0 for CJK ideographs',
        );
        expect(
          style.height,
          isNotNull,
          reason: '${entry.key} must have explicit line height',
        );
        expect(
          style.height,
          inInclusiveRange(1.35, 1.55),
          reason: '${entry.key} height (${style.height}) must be in CJK range [1.35, 1.55]',
        );
      }
    });
  });
}
