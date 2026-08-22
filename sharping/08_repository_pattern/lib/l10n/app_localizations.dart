import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_km.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('km'),
    Locale('zh'),
  ];

  /// Main application title
  ///
  /// In en, this message translates to:
  /// **'Flutter Architecture Boilerplate'**
  String get appTitle;

  /// Title displayed on the posts feed screen
  ///
  /// In en, this message translates to:
  /// **'Posts Feed'**
  String get postsFeedTitle;

  /// Title displayed on the post detail screen
  ///
  /// In en, this message translates to:
  /// **'Post Detail'**
  String get postDetailTitle;

  /// Tooltip and action label for refreshing data
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// Placeholder text inside the search bar
  ///
  /// In en, this message translates to:
  /// **'Search posts by title, body, author...'**
  String get searchHint;

  /// Tooltip and action label for clearing search input
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// Button label to retry a failed operation
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Alternative button label to retry an operation
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// Action label for creating a post
  ///
  /// In en, this message translates to:
  /// **'Create Post'**
  String get createPost;

  /// Label for new post
  ///
  /// In en, this message translates to:
  /// **'New Post'**
  String get newPost;

  /// Dialog title for creating a post
  ///
  /// In en, this message translates to:
  /// **'Create New Post'**
  String get createPostTitle;

  /// Message shown when the post list is empty
  ///
  /// In en, this message translates to:
  /// **'No posts available.'**
  String get noPostsAvailable;

  /// Message shown when search returns no matching posts
  ///
  /// In en, this message translates to:
  /// **'No posts found.'**
  String get noPostsFound;

  /// Message shown when search query produces no matches
  ///
  /// In en, this message translates to:
  /// **'No posts found matching \"{query}\"'**
  String noPostsFoundMatching(String query);

  /// Author attribution prefix
  ///
  /// In en, this message translates to:
  /// **'By {author}'**
  String byAuthor(String author);

  /// Fallback author name when author is unknown
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get anonymous;

  /// Timestamp indicating when the post was created
  ///
  /// In en, this message translates to:
  /// **'Created: {date}'**
  String createdDate(String date);

  /// Title of delete confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Delete Post'**
  String get deletePostTitle;

  /// Content of delete confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this post?'**
  String get deletePostConfirm;

  /// Button label to cancel a dialog or action
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Button label to save a created or edited item
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Button label to confirm deletion
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Button label to publish an item
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// Action label to publish a new post
  ///
  /// In en, this message translates to:
  /// **'Publish Post'**
  String get publishPost;

  /// Prompt encouraging the user to create their first post
  ///
  /// In en, this message translates to:
  /// **'Create your first post'**
  String get createFirstPost;

  /// Label for the post title input field
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleFieldLabel;

  /// Placeholder for the post title input field
  ///
  /// In en, this message translates to:
  /// **'Enter post title'**
  String get titleFieldHint;

  /// Label for the post author input field
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get authorFieldLabel;

  /// Placeholder for the post author input field
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get authorFieldHint;

  /// Label for the post body/content input field
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get contentFieldLabel;

  /// Placeholder for the post body/content input field
  ///
  /// In en, this message translates to:
  /// **'Enter post body'**
  String get contentFieldHint;

  /// Validation error shown when required inputs are empty
  ///
  /// In en, this message translates to:
  /// **'Please fill in all required fields'**
  String get validationError;

  /// Snackbar message indicating post was successfully created
  ///
  /// In en, this message translates to:
  /// **'Created: {title}'**
  String postCreatedSuccess(String title);

  /// Snackbar message indicating post was deleted
  ///
  /// In en, this message translates to:
  /// **'Post deleted successfully'**
  String get postDeletedSuccess;

  /// Error banner message when fetching posts fails
  ///
  /// In en, this message translates to:
  /// **'Failed to load posts. Please try again.'**
  String get errorLoadingPosts;

  /// Generic error description
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// Tooltip and label for toggling dark/light theme
  ///
  /// In en, this message translates to:
  /// **'Toggle Theme'**
  String get toggleTheme;

  /// Button label to clear local cache
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get clearCache;

  /// Snackbar message when local cache is cleared
  ///
  /// In en, this message translates to:
  /// **'Cache cleared successfully'**
  String get cacheClearedSuccess;

  /// Badge text indicating network is connected
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineStatus;

  /// Badge text indicating offline cache mode
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineStatus;

  /// Description of online network connectivity
  ///
  /// In en, this message translates to:
  /// **'Connected to live network API'**
  String get onlineDescription;

  /// Description of offline storage status
  ///
  /// In en, this message translates to:
  /// **'Operating in offline local cache mode'**
  String get offlineDescription;

  /// Title for sign in screen
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginTitle;

  /// Button text to submit credentials
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get loginButton;

  /// Label for email field
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// Label for password field
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// Title for profile screen
  ///
  /// In en, this message translates to:
  /// **'User Profile'**
  String get profileTitle;

  /// Action label to log out
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// Status title for modular isolation verification
  ///
  /// In en, this message translates to:
  /// **'Module Isolation Status'**
  String get moduleIsolationStatus;

  /// Subtitle describing modular dynamic loading
  ///
  /// In en, this message translates to:
  /// **'Dynamically loaded modular packages'**
  String get moduleIsolationSubtitle;

  /// Section header for loaded architecture modules
  ///
  /// In en, this message translates to:
  /// **'Loaded Modules'**
  String get loadedModules;

  /// Description of active modular architecture list
  ///
  /// In en, this message translates to:
  /// **'Active Architecture Modules'**
  String get loadedModulesList;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'km', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'km':
      return AppLocalizationsKm();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}

