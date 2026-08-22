// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Flutter 架构样板';

  @override
  String get postsFeedTitle => '文章列表';

  @override
  String get postDetailTitle => '文章详情';

  @override
  String get refresh => '刷新';

  @override
  String get searchHint => '按标题、内容、作者搜索文章...';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get retry => '重试';

  @override
  String get tryAgain => '重试';

  @override
  String get createPost => '创建文章';

  @override
  String get newPost => '新建文章';

  @override
  String get createPostTitle => '创建新文章';

  @override
  String get noPostsAvailable => '暂无可用文章。';

  @override
  String get noPostsFound => '未找到文章。';

  @override
  String noPostsFoundMatching(String query) {
    return '未找到与 \"$query\" 匹配的文章';
  }

  @override
  String byAuthor(String author) {
    return '作者：$author';
  }

  @override
  String get anonymous => '匿名';

  @override
  String createdDate(String date) {
    return '创建于：$date';
  }

  @override
  String get deletePostTitle => '删除文章';

  @override
  String get deletePostConfirm => '确定要删除此文章吗？';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get publish => '发布';

  @override
  String get publishPost => '发布文章';

  @override
  String get createFirstPost => '创建您的第一篇文章';

  @override
  String get titleFieldLabel => '标题';

  @override
  String get titleFieldHint => '输入文章标题';

  @override
  String get authorFieldLabel => '作者';

  @override
  String get authorFieldHint => '输入您的名字';

  @override
  String get contentFieldLabel => '内容';

  @override
  String get contentFieldHint => '输入文章内容';

  @override
  String get validationError => '请填写所有必填项';

  @override
  String postCreatedSuccess(String title) {
    return '已创建：$title';
  }

  @override
  String get postDeletedSuccess => '文章删除成功';

  @override
  String get errorLoadingPosts => '加载文章失败，请重试。';

  @override
  String get somethingWentWrong => '出错了';

  @override
  String get toggleTheme => '切换主题';

  @override
  String get clearCache => '清除缓存';

  @override
  String get cacheClearedSuccess => '缓存已成功清除';

  @override
  String get onlineStatus => '在线';

  @override
  String get offlineStatus => '离线';

  @override
  String get onlineDescription => '已连接到实时网络 API';

  @override
  String get offlineDescription => '正在离线本地缓存模式下运行';

  @override
  String get loginTitle => '登录';

  @override
  String get loginButton => '登录';

  @override
  String get emailLabel => '电子邮件';

  @override
  String get passwordLabel => '密码';

  @override
  String get profileTitle => '用户资料';

  @override
  String get logout => '退出登录';

  @override
  String get moduleIsolationStatus => '模块隔离状态';

  @override
  String get moduleIsolationSubtitle => '动态加载的模块化包';

  @override
  String get loadedModules => '已加载模块';

  @override
  String get loadedModulesList => '活动架构模块';
}
