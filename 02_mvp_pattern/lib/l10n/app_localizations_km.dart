// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String get appTitle => 'គំរូស្ថាបត្យកម្ម Flutter';

  @override
  String get postsFeedTitle => 'ផ្ទាំងព័ត៌មានអត្ថបទ';

  @override
  String get postDetailTitle => 'ព័ត៌មានលម្អិតអត្ថបទ';

  @override
  String get refresh => 'ផ្ទុកឡើងវិញ';

  @override
  String get searchHint => 'ស្វែងរកអត្ថបទតាមចំណងជើង ខ្លឹមសារ អ្នកនិពន្ធ...';

  @override
  String get clearSearch => 'សម្អាតការស្វែងរក';

  @override
  String get retry => 'ព្យាយាមម្តងទៀត';

  @override
  String get tryAgain => 'សាកល្បងម្តងទៀត';

  @override
  String get createPost => 'បង្កើតអត្ថបទ';

  @override
  String get newPost => 'អត្ថបទថ្មី';

  @override
  String get createPostTitle => 'បង្កើតអត្ថបទថ្មី';

  @override
  String get noPostsAvailable => 'មិនមានអត្ថបទទេ។';

  @override
  String get noPostsFound => 'រកមិនឃើញអត្ថបទទេ។';

  @override
  String noPostsFoundMatching(String query) {
    return 'រកមិនឃើញអត្ថបទដែលត្រូវនឹង \"$query\" ទេ';
  }

  @override
  String byAuthor(String author) {
    return 'ដោយ $author';
  }

  @override
  String get anonymous => 'អនាមិក';

  @override
  String createdDate(String date) {
    return 'បានបង្កើត៖ $date';
  }

  @override
  String get deletePostTitle => 'លុបអត្ថបទ';

  @override
  String get deletePostConfirm => 'តើអ្នកពិតជាចង់លុបអត្ថបទនេះមែនទេ?';

  @override
  String get cancel => 'បោះបង់';

  @override
  String get save => 'រក្សាទុក';

  @override
  String get delete => 'លុប';

  @override
  String get publish => 'បោះពុម្ពផ្សាយ';

  @override
  String get publishPost => 'ផ្សាយអត្ថបទ';

  @override
  String get createFirstPost => 'បង្កើតអត្ថបទដំបូងរបស់អ្នក';

  @override
  String get titleFieldLabel => 'ចំណងជើង';

  @override
  String get titleFieldHint => 'បញ្ចូលចំណងជើងអត្ថបទ';

  @override
  String get authorFieldLabel => 'អ្នកនិពន្ធ';

  @override
  String get authorFieldHint => 'បញ្ចូលឈ្មោះរបស់អ្នក';

  @override
  String get contentFieldLabel => 'ខ្លឹមសារ';

  @override
  String get contentFieldHint => 'បញ្ចូលខ្លឹមសារអត្ថបទ';

  @override
  String get validationError => 'សូមបំពេញគ្រប់ប្រអប់ដែលទាមទារ';

  @override
  String postCreatedSuccess(String title) {
    return 'បានបង្កើត៖ $title';
  }

  @override
  String get postDeletedSuccess => 'បានលុបអត្ថបទដោយជោគជ័យ';

  @override
  String get errorLoadingPosts =>
      'បរាជ័យក្នុងការទាញយកអត្ថបទ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get somethingWentWrong => 'មានបញ្ហាអ្វីមួយបានកើតឡើង';

  @override
  String get toggleTheme => 'ប្តូររចនាប័ទ្ម';

  @override
  String get clearCache => 'សម្អាតឃ្លាំងសម្ងាត់';

  @override
  String get cacheClearedSuccess => 'បានសម្អាតឃ្លាំងសម្ងាត់ដោយជោគជ័យ';

  @override
  String get onlineStatus => 'លើបណ្តាញ';

  @override
  String get offlineStatus => 'ក្រៅបណ្តាញ';

  @override
  String get onlineDescription => 'បានភ្ជាប់ទៅកាន់បណ្តាញផ្ទាល់ API';

  @override
  String get offlineDescription =>
      'កំពុងដំណើរការក្នុងរបៀបឃ្លាំងសម្ងាត់មូលដ្ឋានក្រៅបណ្តាញ';

  @override
  String get loginTitle => 'ចូលគណនី';

  @override
  String get loginButton => 'ចូល';

  @override
  String get emailLabel => 'អ៊ីមែល';

  @override
  String get passwordLabel => 'ពាក្យសម្ងាត់';

  @override
  String get profileTitle => 'ប្រវត្តិរូបអ្នកប្រើប្រាស់';

  @override
  String get logout => 'ចាកចេញ';

  @override
  String get moduleIsolationStatus => 'ស្ថានភាពភាពដាច់ដោយឡែកនៃម៉ូឌុល';

  @override
  String get moduleIsolationSubtitle =>
      'កញ្ចប់ម៉ូឌុលដែលបានផ្ទុកដោយស្វ័យប្រវត្តិ';

  @override
  String get loadedModules => 'ម៉ូឌុលដែលបានផ្ទុក';

  @override
  String get loadedModulesList => 'ម៉ូឌុលស្ថាបត្យកម្មសកម្ម';
}
