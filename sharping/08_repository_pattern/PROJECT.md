# Project: Enterprise Design System Sharpening (Repository Pattern)

## Architecture
- **Layer 1: Core Design System Tokens & Assets** (`lib/core/design_system/tokens/`, `assets/fonts/`):
  - Local font assets (Inter, KantumruyPro, NotoSansSC, Roboto, Battambang).
  - `AppTypography`: multi-script fallback chains (`['Inter', 'KantumruyPro', 'NotoSansSC', 'Roboto', 'sans-serif']`) and `AppTypography.forLocale(Locale locale)` for script-adaptive line-heights and letter-spacing.
  - `AppMotion`: `AppDurations` (fast: 150ms, normal: 250ms, slow: 400ms) and `AppCurves` (emphasized, decelerate, spring).
  - `AppHaptics`: platform haptic feedback wrappers (`selection()`, `light()`, `medium()`, `heavy()`, `success()`, `warning()`, `error()`).
- **Layer 2: Localization & State** (`lib/l10n/`, `lib/presentation/view_models/`):
  - 3-language ARB definitions (`app_en.arb`, `app_km.arb`, `app_zh.arb`) with 53 complete keys.
  - Committed `AppLocalizations`, `AppLocalizationsEn`, `AppLocalizationsKm`, and `AppLocalizationsZh`.
  - `LocaleViewModel`: reactive locale switching (`en`, `km`, `zh`) integrated with `MaterialApp`.
  - 3-way language switcher in Showcase screen header and Post Feed app bar.
- **Layer 3: Global Services & Components** (`lib/core/design_system/components/feedback/`, `lib/core/design_system/components/`):
  - `AppToast`: context-less overlay manager with `GlobalKey<NavigatorState>` registered in `MaterialApp`.
  - Component token integration: motion and haptics wired into interactive controls and animated containers.
- **Layer 4: Showcase Gallery & Developer Experience** (`lib/presentation/views/design_system_showcase/`):
  - `ComponentPreviewCard` with 1-click code copying, tactile haptic response, and toast confirmation.
  - All 54 components across 7 layers equipped with production-ready Dart invocation code snippets.
- **Layer 5: Automated Testing & Quality Assurance** (`test/`):
  - Unit and widget tests across all new modules and features.
  - 100% test execution pass rate on `flutter test` and 0 issues on `dart analyze`.

## Feature Inventory
| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | Bundled Local Fonts | TTF font assets for EN (Inter, Roboto), KM (KantumruyPro, Battambang), ZH (NotoSansSC) in `assets/fonts/` | M1 | ORIGINAL_REQUEST §R1 |
| 2 | `pubspec.yaml` Font Manifest | Explicit `flutter: fonts:` registration for all families and weights | M1 | ORIGINAL_REQUEST §R1 |
| 3 | Fallback Chains in `AppTypography` | Multi-script `fontFamilyFallback` chains across all static text styles | M1 | ORIGINAL_REQUEST §R2 |
| 4 | `AppTypography.forLocale()` | Script-adaptive line-heights (Khmer >= 1.55, CJK 1.35-1.5), tracking, and `AppTypographyData` | M1 | ORIGINAL_REQUEST §R2 |
| 5 | Chinese ARB Catalog | `lib/l10n/app_zh.arb` with all 53 localized keys matching EN and KM | M2 | ORIGINAL_REQUEST §R3 |
| 6 | `AppLocalizationsZh` & Generator | `AppLocalizationsZh` class and updated `AppLocalizations` supporting `[Locale('en'), Locale('km'), Locale('zh')]` | M2 | ORIGINAL_REQUEST §R3 |
| 7 | `LocaleViewModel` & `MaterialApp` Binding | Reactive locale state management and delegates wired into `lib/app.dart` | M2 | ORIGINAL_REQUEST §R3 |
| 8 | 3-Way Language Switcher | 3-way toggle (EN / KM / ZH) on Showcase header and Post Feed app bar | M2 | ORIGINAL_REQUEST §R3 |
| 9 | Localized View Binding | Bind PostFeedScreen, PostCardWidget, and CreatePostDialog to `AppLocalizations` | M2 | ORIGINAL_REQUEST §R3 |
| 10 | Motion Tokens (`AppMotion`) | Standard `AppDurations` (fast, normal, slow) and `AppCurves` (emphasized, decelerate, spring) | M3 | ORIGINAL_REQUEST §R4 |
| 11 | Haptic Tokens (`AppHaptics`) | Safe haptic feedback wrappers (`selection()`, `light()`, `success()`, `error()`, etc.) | M3 | ORIGINAL_REQUEST §R4 |
| 12 | Component Motion Integration | Refactor accordion, drawer, bottom sheet, segmented control, slider, carousel, skeleton to use `AppMotion` | M3 | ORIGINAL_REQUEST §R4 |
| 13 | Component Haptic Integration | Wire haptics into buttons, switches, sliders, checkboxes, radio groups, pull-to-refresh | M3 | ORIGINAL_REQUEST §R4 |
| 14 | Global Toast Manager (`AppToast`) | Context-less overlay toast service with `GlobalKey<NavigatorState>` and animated entry | M4 | ORIGINAL_REQUEST §R5 |
| 15 | Showcase Code Copy Action | 1-click "Copy Dart Code" action in `ComponentPreviewCard` with clipboard, haptics, and toast | M4 | ORIGINAL_REQUEST §R5 |
| 16 | Showcase 54 Component Snippets | Supply production-ready invocation snippets for all 54 components across 7 layers | M4 | ORIGINAL_REQUEST §R5 |
| 17 | Automated Unit & Widget Tests | Test suite covering fonts, typography, zh l10n, motion, haptics, toast overlay, and showcase copy | M5 | ORIGINAL_REQUEST §R6 |
| 18 | 100% Test Pass Rate & 0 Analyze Issues | Verify full test suite passes with 0 failures and `dart analyze` reports 0 issues | M5 | ORIGINAL_REQUEST §R6 |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| M1 | Fonts & Locale-Aware Typography | R1, R2 (Font files in `assets/fonts/`, `pubspec.yaml`, `AppTypography` fallbacks and `forLocale()`) | none | IN_PROGRESS |
| M2 | Chinese Localization & 3-Way Switcher | R3 (`app_zh.arb`, `AppLocalizationsZh`, `LocaleViewModel`, 3-way switcher on Showcase & Feed) | M1 | PLANNED |
| M3 | Centralized Motion & Haptic Tokens | R4 (`AppMotion`, `AppDurations`, `AppCurves`, `AppHaptics`, component integrations) | none | PLANNED |
| M4 | Global Toast Overlay & Showcase 54 Snippets | R5 (`AppToast` service, `navigatorKey`, 1-click copy on all 54 components) | M3 | PLANNED |
| M5 | E2E Testing, Static Analysis & Final Audit | R6 (Full automated test suite, 100% flutter test pass rate, 0 issues on dart analyze) | M1, M2, M3, M4 | PLANNED |

## Interface Contracts

### `AppTypography` Contract
```dart
abstract class AppTypography {
  static const List<String> fallbackChain = [
    'Inter',
    'KantumruyPro',
    'NotoSansSC',
    'Roboto',
    'sans-serif',
  ];

  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: fallbackChain,
    fontSize: 32.0,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.75,
    height: 1.25,
  );
  // ... static const titleLarge, titleMedium, bodyLarge, bodyMedium, bodySmall

  static AppTypographyData forLocale(Locale locale);
}

class AppTypographyData {
  final String fontFamily;
  final List<String> fontFamilyFallback;
  final TextStyle displayLarge;
  final TextStyle titleLarge;
  final TextStyle titleMedium;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;

  TextTheme toTextTheme();
}
```

### `LocaleViewModel` Contract
```dart
class LocaleViewModel extends ChangeNotifier {
  Locale get locale;
  List<Locale> get supportedLocales;
  void setLocale(Locale newLocale);
  void setLanguageCode(String languageCode);
}
```

### `AppMotion` & `AppHaptics` Contract
```dart
abstract class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
}

abstract class AppCurves {
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;
  static const Curve decelerate = Curves.easeOutCubic;
  static const Curve standard = Curves.easeInOutCubic;
  static const Curve spring = Curves.elasticOut;
}

abstract class AppHaptics {
  static bool enabled = true;
  static Future<void> selection();
  static Future<void> light();
  static Future<void> medium();
  static Future<void> heavy();
  static Future<void> success();
  static Future<void> warning();
  static Future<void> error();
  static Future<void> vibrate();
}
```

### `AppToast` Contract
```dart
enum AppToastType { success, error, warning, info }

class AppToast {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  static void show(String message, {AppToastType type = AppToastType.info, Duration? duration, VoidCallback? onTap});
  static void showSuccess(String message, {Duration? duration});
  static void showError(String message, {Duration? duration});
  static void showWarning(String message, {Duration? duration});
  static void showInfo(String message, {Duration? duration});
  static void dismiss();
}
```

### `ComponentPreviewCard` Contract
```dart
class ComponentPreviewCard extends StatelessWidget {
  final String title;
  final String description;
  final Widget child;
  final String? badgeText;
  final Color? badgeColor;
  final List<Widget>? actions;
  final String? codeSnippet; // 1-click code copying
}
```

## Code Layout
- `assets/fonts/`: Bundled TrueType font binaries
- `lib/core/design_system/tokens/`: `app_typography.dart`, `app_motion.dart`, `app_haptics.dart`, `tokens.dart`
- `lib/core/design_system/components/feedback/`: `app_toast.dart`, `feedback.dart`
- `lib/l10n/`: `app_en.arb`, `app_km.arb`, `app_zh.arb`, `app_localizations.dart`, `app_localizations_zh.dart`
- `lib/presentation/view_models/`: `locale_view_model.dart`
- `lib/presentation/views/design_system_showcase/`: `widgets/component_preview_card.dart`, `widgets/showcase_header.dart`, `sections/*.dart`
- `test/unit/`: Unit tests for tokens, localization, view models
- `test/widget/`: Widget tests for UI components, toast overlay, showcase screen
