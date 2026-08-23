# Project: BuildContext Extensions for Provider & Presentation Refactoring

## Architecture
This project delivers an enterprise-grade `BuildContext` extensions library for Provider in `08_repository_pattern`, offering React Hook-style 1-line syntax for Localization, Theme & Design System tokens, Global Toasts, and Fine-Grained ViewModel Selectors. It enforces Provider's Golden Rule (`watch`/`select` for build tree subscriptions, `read` for callback actions) and eliminates verbose boilerplate.

### Module Boundaries & Data Flow
- `lib/core/extensions/context_extensions.dart`: Defines extensions on `BuildContext` partitioned into 4 domains:
  1. Localization (`l10n`, `locale`, `currentLanguageCode`, `cycleLocale()`, `setLocale()`)
  2. Theme & Design System (`appTheme`, `isDarkMode`, `toggleTheme()`, `setThemeMode()`)
  3. Global Toasts (`showSuccess()`, `showError()`, `showWarning()`, `showInfo()`, `dismissToast()`)
  4. Fine-Grained Selectors & Actions (`selectPost<T>()`, `isPostsLoading`, `postCount`, `postError`, `refreshPosts()`)
- `lib/core/extensions/extensions.dart`: Barrel export file.
- `lib/presentation/view_models/`: `LocaleViewModel`, `ThemeViewModel`, `PostViewModel`.
- `lib/presentation/views/`: Refactored presentation widgets using 1-line extensions.
- `test/unit/core/context_extensions_test.dart`: Unit test suite.
- `test/widget/core/context_extensions_widget_test.dart`: Widget test suite with rebuild isolation verification.
- `test/widget/core/context_extensions_adversarial_challenger_test.dart`: Adversarial stress tests (selectors & concurrency).
- `test/widget/core/context_extensions_adversarial_stress_test.dart`: Adversarial stress tests (theme, locale & toasts).

## Feature Inventory
| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | `context.l10n` | Non-null `AppLocalizations` getter subscribing to locale | M1 | ORIGINAL_REQUEST §R1.1 |
| 2 | `context.locale` | Watched active `Locale` from `LocaleViewModel` | M1 | ORIGINAL_REQUEST §R1.1 |
| 3 | `context.currentLanguageCode` | Watched language code string (`'en'`, `'km'`, `'zh'`) | M1 | ORIGINAL_REQUEST §R1.1 |
| 4 | `context.cycleLocale()` | Action callback cycling locales (EN -> KM -> ZH -> EN) | M1 | ORIGINAL_REQUEST §R1.1 |
| 5 | `context.setLocale(Locale)` | Action callback setting explicit locale | M1 | ORIGINAL_REQUEST §R1.1 |
| 6 | `context.appTheme` | Design system tokens from `AppThemeExtension` | M1 | ORIGINAL_REQUEST §R1.2 |
| 7 | `context.isDarkMode` | Watched boolean indicating dark mode status | M1 | ORIGINAL_REQUEST §R1.2 |
| 8 | `context.toggleTheme()` | Action callback toggling light/dark mode | M1 | ORIGINAL_REQUEST §R1.2 |
| 9 | `context.setThemeMode(ThemeMode)` | Action callback setting explicit theme mode | M1 | ORIGINAL_REQUEST §R1.2 |
| 10 | `context.showSuccess(msg)` | Toast action displaying success snackbar | M1 | ORIGINAL_REQUEST §R1.3 |
| 11 | `context.showError(msg)` | Toast action displaying error snackbar | M1 | ORIGINAL_REQUEST §R1.3 |
| 12 | `context.showWarning(msg)` | Toast action displaying warning snackbar | M1 | ORIGINAL_REQUEST §R1.3 |
| 13 | `context.showInfo(msg)` | Toast action displaying info snackbar | M1 | ORIGINAL_REQUEST §R1.3 |
| 14 | `context.selectPost<T>(selector)` | Fine-grained selector on `PostViewModel` | M1 | ORIGINAL_REQUEST §R1.4 |
| 15 | `context.isPostsLoading` | Fine-grained boolean selector for `isLoading` | M1 | ORIGINAL_REQUEST §R1.4 |
| 16 | `context.postCount` | Fine-grained integer selector for post count | M1 | ORIGINAL_REQUEST §R1.4 |
| 17 | `context.postError` | Fine-grained nullable string selector for error | M1 | ORIGINAL_REQUEST §R1.4 |
| 18 | `context.refreshPosts()` | Action callback executing `fetchPosts(forceRefresh: true)` | M1 | ORIGINAL_REQUEST §R1.4 |
| 19 | Refactor `post_feed_screen.dart` | Clean 1-liners for theme, l10n, selectors, toasts | M2 | ORIGINAL_REQUEST §R2 |
| 20 | Refactor `showcase_header.dart` | Clean 1-liners for theme toggle and dark mode | M2 | ORIGINAL_REQUEST §R2 |
| 21 | Refactor `component_preview_card.dart` | Clean 1-liner for toast copy feedback | M2 | ORIGINAL_REQUEST §R2 |
| 22 | Refactor `create_post_dialog.dart` | Clean 1-liners for non-null `context.l10n` | M2 | ORIGINAL_REQUEST §R2 |
| 23 | Refactor `post_card_widget.dart` | Clean 1-liners for `l10n` and `isDarkMode` | M2 | ORIGINAL_REQUEST §R2 |
| 24 | Refactor `app_language_switcher.dart` | Clean 1-liners for locale getters and actions | M2 | ORIGINAL_REQUEST §R2 |
| 25 | Unit test suite | Dedicated unit tests for all extensions & fallback | M3 | ORIGINAL_REQUEST §R3 |
| 26 | Widget test suite | Dedicated widget tests for reactivity & rebuild isolation | M3 | ORIGINAL_REQUEST §R3 |
| 27 | 100% Test Pass & 0 Analyzer Issues | Automated test run & static analysis verification | M4 | ORIGINAL_REQUEST §Acceptance Criteria |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| M1 | Core Extensions Library | `lib/core/extensions/context_extensions.dart`, barrel `extensions.dart`, `LocaleViewModel.cycleLocale()` | none | DONE |
| M2 | Presentation Widgets Refactoring | Refactor 6 target presentation widgets to use clean 1-liners | M1 | DONE |
| M3 | Automated Tests (Unit & Widget) | Implement `context_extensions_test.dart` and `context_extensions_widget_test.dart` | M1, M2 | DONE |
| M4 | Final Quality Gate & Forensic Audit | Challengers, Reviewers, Forensic Auditor, full test execution & dart analyze | M3 | DONE |

## Interface Contracts
### `BuildContext` Extensions Contract (`lib/core/extensions/context_extensions.dart`)
```dart
extension LocalizationContextExtensions on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
  Locale get locale => watch<LocaleViewModel>().locale;
  String get currentLanguageCode => watch<LocaleViewModel>().currentLanguageCode;
  void cycleLocale() => read<LocaleViewModel>().cycleLocale();
  void setLocale(Locale loc) => read<LocaleViewModel>().setLocale(loc);
}

extension ThemeContextExtensions on BuildContext {
  AppThemeExtension get appTheme =>
      Theme.of(this).extension<AppThemeExtension>() ?? AppThemeExtension.light();
  bool get isDarkMode => watch<ThemeViewModel>().isDarkMode;
  void toggleTheme() => read<ThemeViewModel>().toggleTheme();
  void setThemeMode(ThemeMode mode) => read<ThemeViewModel>().setThemeMode(mode);
}

extension ToastContextExtensions on BuildContext {
  void showSuccess(String message, {Duration duration = const Duration(seconds: 2)}) =>
      AppToastService.showSuccess(message, duration: duration);
  void showError(String message, {Duration duration = const Duration(seconds: 3)}) =>
      AppToastService.showError(message, duration: duration);
  void showWarning(String message, {Duration duration = const Duration(seconds: 3)}) =>
      AppToastService.showWarning(message, duration: duration);
  void showInfo(String message, {Duration duration = const Duration(seconds: 2)}) =>
      AppToastService.showInfo(message, duration: duration);
  void dismissToast() => AppToastService.dismiss();
}

extension PostContextExtensions on BuildContext {
  T selectPost<T>(T Function(PostViewModel vm) selector) =>
      select<PostViewModel, T>(selector);
  bool get isPostsLoading => selectPost((vm) => vm.isLoading);
  int get postCount => selectPost((vm) => vm.posts.length);
  String? get postError => selectPost((vm) => vm.errorMessage);
  Future<void> refreshPosts() =>
      read<PostViewModel>().fetchPosts(forceRefresh: true);
}
```

## Code Layout
- `lib/core/extensions/context_extensions.dart`: Main extension file
- `lib/core/extensions/extensions.dart`: Barrel export
- `lib/presentation/view_models/locale_view_model.dart`: Locale ViewModel (`cycleLocale` added)
- `lib/presentation/views/post_feed_screen.dart`: Main post feed
- `lib/presentation/views/design_system_showcase/widgets/showcase_header.dart`: Showcase header
- `lib/presentation/views/design_system_showcase/widgets/component_preview_card.dart`: Preview card
- `lib/presentation/views/widgets/create_post_dialog.dart`: Post dialog
- `lib/presentation/views/widgets/post_card_widget.dart`: Post card
- `lib/presentation/views/widgets/app_language_switcher.dart`: Language switcher
- `test/unit/core/context_extensions_test.dart`: Unit tests
- `test/widget/core/context_extensions_widget_test.dart`: Widget tests
- `test/widget/core/context_extensions_adversarial_challenger_test.dart`: Adversarial tests (selectors & concurrency)
- `test/widget/core/context_extensions_adversarial_stress_test.dart`: Adversarial tests (theme, locale & toasts)
