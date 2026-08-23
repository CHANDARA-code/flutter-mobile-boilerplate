import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../presentation/view_models/locale_view_model.dart';
import '../../presentation/view_models/post_view_model.dart';
import '../../presentation/view_models/theme_view_model.dart';
import '../design_system/tokens/app_responsive_spacing.dart';
import '../design_system/tokens/app_text_scaler.dart';
import '../services/app_toast_service.dart';

export '../design_system/theme/app_theme_extension.dart'
    show AppThemeContext, AppThemeExtension;
export '../design_system/tokens/app_responsive_spacing.dart'
    show ResponsiveSpacing, ResponsiveSpacingData, SpacingTier;


/// Extension methods on [BuildContext] providing clean 1-line syntax for Localization.
extension LocalizationContextExtensions on BuildContext {
  /// Active localized strings instance. Rebuilds on locale change.
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  /// Watched active [Locale] from [LocaleViewModel]. Rebuilds on locale change.
  Locale get locale => watch<LocaleViewModel>().locale;

  /// Watched active ISO language code (e.g. 'en', 'km', 'zh') from [LocaleViewModel].
  String get currentLanguageCode => watch<LocaleViewModel>().currentLanguageCode;

  /// Action callback to cycle through supported locales (EN -> KM -> ZH -> EN).
  void cycleLocale() => read<LocaleViewModel>().cycleLocale();

  /// Action callback to set an explicit [Locale].
  void setLocale(Locale loc) => read<LocaleViewModel>().setLocale(loc);
}

/// Extension methods on [BuildContext] providing clean 1-line syntax for Theme and Design System.
extension ThemeContextExtensions on BuildContext {
  /// Watched boolean indicating whether dark mode is currently active. Rebuilds on theme change.
  bool get isDarkMode => watch<ThemeViewModel>().isDarkMode;

  /// Action callback to toggle between light and dark theme modes.
  void toggleTheme() => read<ThemeViewModel>().toggleTheme();

  /// Action callback to set an explicit [ThemeMode].
  void setThemeMode(ThemeMode mode) => read<ThemeViewModel>().setThemeMode(mode);
}


/// Extension methods on [BuildContext] providing clean 1-line syntax for Global Toasts and Feedback.
extension ToastContextExtensions on BuildContext {
  /// Shows a floating success toast banner.
  void showSuccess(
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) =>
      AppToastService.showSuccess(
        message,
        duration: duration,
      );

  /// Shows a floating error toast banner.
  void showError(
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) =>
      AppToastService.showError(
        message,
        duration: duration,
      );

  /// Shows a floating warning toast banner.
  void showWarning(
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) =>
      AppToastService.showWarning(
        message,
        duration: duration,
      );

  /// Shows a floating info toast banner.
  void showInfo(
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) =>
      AppToastService.showInfo(
        message,
        duration: duration,
      );

  /// Dismisses any currently visible toast banner.
  void dismissToast() => AppToastService.dismiss();
}

/// Extension methods on [BuildContext] providing clean 1-line syntax for fine-grained [PostViewModel] selectors and actions.
extension PostContextExtensions on BuildContext {
  /// Fine-grained selector on [PostViewModel] ensuring rebuild only when selected value changes.
  T selectPost<T>(T Function(PostViewModel vm) selector) =>
      select<PostViewModel, T>(selector);

  /// Fine-grained selector for post loading status. Rebuilds only when isLoading changes.
  bool get isPostsLoading => selectPost((PostViewModel vm) => vm.isLoading);

  /// Fine-grained selector for total post count. Rebuilds only when post list length changes.
  int get postCount => selectPost((PostViewModel vm) => vm.posts.length);

  /// Fine-grained selector for post error message. Rebuilds only when error message changes.
  String? get postError => selectPost((PostViewModel vm) => vm.errorMessage);

  /// Triggers a cloud force-refresh fetch of posts. For callback use.
  Future<void> refreshPosts() =>
      read<PostViewModel>().fetchPosts(forceRefresh: true);
}

/// Extension methods on [BuildContext] for clamped text scale factor.
///
/// These read directly from [MediaQuery] (no Provider subscription) — they
/// rebuild only when [MediaQueryData] changes, which happens at most once
/// per OS-level accessibility font-size change.
extension TextScaleContextExtensions on BuildContext {
  /// Returns the device text scale factor clamped to [AppTextScaler.minScale]–
  /// [AppTextScaler.maxScale] (0.85–1.4). Use for custom painters or manual
  /// size calculations where [TextScaler] cannot be applied automatically.
  ///
  /// ```dart
  /// final iconSize = 24.0 * context.textScaleFactor;
  /// ```
  double get textScaleFactor => AppTextScaler.clampedValue(this);

  /// Whether the device has accessibility large-font enabled (raw scale > 1.0).
  bool get isLargeFont => AppTextScaler.isLargeFont(this);
}

/// Extension methods on [BuildContext] for responsive spacing tokens.
///
/// Returns a [ResponsiveSpacingData] with breakpoint-adaptive gutter,
/// contentPadding, cardGap, and sectionGap values.
///
/// ```dart
/// final spacing = context.responsiveSpacing;
/// SizedBox(height: spacing.cardGap)
/// Padding(padding: spacing.horizontalInsets, child: ...)
/// ```
extension ResponsiveSpacingContextExtensions on BuildContext {
  /// Returns the [ResponsiveSpacingData] matching the current viewport:
  /// - compact  (< 768 px): gutter 8, pad 12
  /// - regular  (768–1200 px): gutter 16, pad 24
  /// - expanded (> 1200 px): gutter 24, pad 32
  ResponsiveSpacingData get responsiveSpacing => ResponsiveSpacing.of(this);
}
