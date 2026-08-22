// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flutter Architecture Boilerplate';

  @override
  String get postsFeedTitle => 'Posts Feed';

  @override
  String get postDetailTitle => 'Post Detail';

  @override
  String get refresh => 'Refresh';

  @override
  String get searchHint => 'Search posts by title, body, author...';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get retry => 'Retry';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get createPost => 'Create Post';

  @override
  String get newPost => 'New Post';

  @override
  String get createPostTitle => 'Create New Post';

  @override
  String get noPostsAvailable => 'No posts available.';

  @override
  String get noPostsFound => 'No posts found.';

  @override
  String noPostsFoundMatching(String query) {
    return 'No posts found matching \"$query\"';
  }

  @override
  String byAuthor(String author) {
    return 'By $author';
  }

  @override
  String get anonymous => 'Anonymous';

  @override
  String createdDate(String date) {
    return 'Created: $date';
  }

  @override
  String get deletePostTitle => 'Delete Post';

  @override
  String get deletePostConfirm => 'Are you sure you want to delete this post?';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get publish => 'Publish';

  @override
  String get publishPost => 'Publish Post';

  @override
  String get createFirstPost => 'Create your first post';

  @override
  String get titleFieldLabel => 'Title';

  @override
  String get titleFieldHint => 'Enter post title';

  @override
  String get authorFieldLabel => 'Author';

  @override
  String get authorFieldHint => 'Enter your name';

  @override
  String get contentFieldLabel => 'Content';

  @override
  String get contentFieldHint => 'Enter post body';

  @override
  String get validationError => 'Please fill in all required fields';

  @override
  String postCreatedSuccess(String title) {
    return 'Created: $title';
  }

  @override
  String get postDeletedSuccess => 'Post deleted successfully';

  @override
  String get errorLoadingPosts => 'Failed to load posts. Please try again.';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get toggleTheme => 'Toggle Theme';

  @override
  String get clearCache => 'Clear Cache';

  @override
  String get cacheClearedSuccess => 'Cache cleared successfully';

  @override
  String get onlineStatus => 'Online';

  @override
  String get offlineStatus => 'Offline';

  @override
  String get onlineDescription => 'Connected to live network API';

  @override
  String get offlineDescription => 'Operating in offline local cache mode';

  @override
  String get loginTitle => 'Sign In';

  @override
  String get loginButton => 'Log In';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get profileTitle => 'User Profile';

  @override
  String get logout => 'Log Out';

  @override
  String get moduleIsolationStatus => 'Module Isolation Status';

  @override
  String get moduleIsolationSubtitle => 'Dynamically loaded modular packages';

  @override
  String get loadedModules => 'Loaded Modules';

  @override
  String get loadedModulesList => 'Active Architecture Modules';
}
