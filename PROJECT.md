# Project: Flutter Architecture Boilerplate Enterprise Upgrade

## Architecture
- 10 standalone architecture boilerplate projects (`01_mvc_pattern` through `09_modular_pattern` and `sharping/08_repository_pattern`).
- Layer isolation: Presentation / UI Layer, Logic / State Layer, and Data / Repository Layer.
- Internationalization: `flutter_localizations` + `intl` + `l10n.yaml` + multi-locale ARB (`en`, `km`).
- Responsiveness: `LayoutBuilder` + `MediaQuery.sizeOf(context)` + `ConstrainedBox` (Mobile <600px, Tablet 600-1024px, Desktop >=1024px).
- Native Runners: Android (Kotlin DSL, `com.org.enterprise.<pattern_name>`) and iOS (`Runner.xcodeproj`, `com.org.enterprise.<pattern_name>`).
- Testing: Unit tests, Contract tests, Widget tests (Responsive, l10n, CRUD flows), and Integration tests.

## Feature Inventory
| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | Native Platform Runners Scaffolding | Generate valid `android/` and `ios/` runners for projects 01-09 with bundle ID `com.org.enterprise.<pattern_name>` | M1 | ORIGINAL_REQUEST §1 |
| 2 | Android Gradle & Manifest Configuration | Configure `build.gradle.kts`, `settings.gradle.kts`, `gradle-wrapper.properties` (Gradle 8.14), `AndroidManifest.xml`, `MainActivity.kt` (Java 17) | M1 | ORIGINAL_REQUEST §1 |
| 3 | iOS Xcode & Info.plist Configuration | Configure `Runner.xcodeproj` (`PRODUCT_BUNDLE_IDENTIFIER`), `Info.plist`, `Podfile` | M1 | ORIGINAL_REQUEST §1 |
| 4 | Git Tracking Configuration | Ensure `gradlew`, `gradle-wrapper.jar`, and native source files are tracked in Git | M1 | ORIGINAL_REQUEST §1 |
| 5 | Localization Dependencies & Config | Add `flutter_localizations`, `intl`, `flutter: generate: true` to `pubspec.yaml` and configure `l10n.yaml` across all 10 projects | M2 | ORIGINAL_REQUEST §2 |
| 6 | Multi-Locale ARB Dictionary | Author `lib/l10n/app_en.arb` and `lib/l10n/app_km.arb` covering all titles, labels, dialogs, cache status, error messages, and parameters | M2 | ORIGINAL_REQUEST §2 |
| 7 | MaterialApp Localization Injection | Inject `AppLocalizations.delegate`, `GlobalMaterialLocalizations.delegate`, `GlobalWidgetsLocalizations.delegate`, `GlobalCupertinoLocalizations.delegate` and `supportedLocales` | M2 | ORIGINAL_REQUEST §2 |
| 8 | Type-Safe String Consumption | Refactor all hardcoded UI strings to `AppLocalizations.of(context)!` across all 10 projects | M2 | ORIGINAL_REQUEST §2 |
| 9 | Adaptive Responsive Layout System | Implement `LayoutBuilder`, `MediaQuery.sizeOf(context)`, and `ConstrainedBox` for list/grid layouts and dialogs | M3 | ORIGINAL_REQUEST §3 |
| 10 | Strict Architectural Layer Isolation | Ensure logic/domain/data layers do not import UI or layout dependencies | M3 | ORIGINAL_REQUEST §3 |
| 11 | Component Widget Tests: Responsive Viewports | Test layout transitions and no-overflow across mobile, tablet, desktop, and 4K viewports | M4 | ORIGINAL_REQUEST §4 |
| 12 | Component Widget Tests: Localization Switching | Test rendering in English (`en`) and reactive switching to Khmer (`km`) | M4 | ORIGINAL_REQUEST §4 |
| 13 | Component Widget Tests: User Interaction Flows | Test deterministic tapping, search input/filtering, theme toggle, and CRUD dialogs | M4 | ORIGINAL_REQUEST §4 |
| 14 | Workspace Test Suite & Build Verification | Fix pre-existing test compilation/assertion issues and verify 100% test pass rate across all 10 projects | M4 | ORIGINAL_REQUEST §5 |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| M1 | Native Platform Runners & Git Tracking | Generate and configure `android/` and `ios/` runners across projects 01-09 with bundle ID `com.org.enterprise.<pattern_name>`, configure Gradle & Xcode, update `.gitignore` | none | DONE (Verified CLEAN by auditor_m1_1) |
| M2 | Flutter Localization (`l10n`) Infrastructure | Configure `l10n.yaml`, `pubspec.yaml`, create `app_en.arb` and `app_km.arb`, wire `AppLocalizations` delegates, refactor UI strings | M1 | IN_PROGRESS |
| M3 | Adaptive & Responsive Layout Architecture | Apply `LayoutBuilder`, `MediaQuery.sizeOf(context)`, `ConstrainedBox` with breakpoints (Mobile, Tablet, Desktop) and enforce layer isolation | M2 | PLANNED |
| M4 | Comprehensive Widget Tests & 100% Pass Rate | Author `test/widget/` responsive, l10n, and interaction tests; fix legacy test issues; achieve 100% test pass rate | M1, M2, M3 | PLANNED |

## Interface Contracts
### Localization Contract (`AppLocalizations`)
- English (`lib/l10n/app_en.arb`) and Khmer (`lib/l10n/app_km.arb`).
- Keys: `appTitle`, `postsFeedTitle`, `postDetailTitle`, `refresh`, `searchHint`, `clearSearch`, `retry`, `tryAgain`, `createPost`, `newPost`, `createPostTitle`, `noPostsAvailable`, `noPostsFound`, `noPostsFoundMatching(query)`, `byAuthor(author)`, `anonymous`, `createdDate(date)`, `deletePostTitle`, `deletePostConfirm`, `cancel`, `save`, `delete`, `publish`, `publishPost`, `createFirstPost`, `titleFieldLabel`, `titleFieldHint`, `authorFieldLabel`, `authorFieldHint`, `contentFieldLabel`, `contentFieldHint`, `validationError`, `postCreatedSuccess(title)`, `postDeletedSuccess`, `errorLoadingPosts`, `somethingWentWrong`, `toggleTheme`, `clearCache`, `cacheClearedSuccess`, `onlineStatus`, `offlineStatus`, `onlineDescription`, `offlineDescription`, `loginTitle`, `loginButton`, `emailLabel`, `passwordLabel`, `profileTitle`, `logout`, `moduleIsolationStatus`, `moduleIsolationSubtitle`, `loadedModules`, `loadedModulesList`.

### Responsive Layout Contract (`ResponsiveLayout`)
- Breakpoints:
  - Mobile: `maxWidth < 600.0` (Single-column `ListView`)
  - Tablet: `600.0 <= maxWidth < 1024.0` (Two-column `GridView` or constrained list)
  - Desktop: `maxWidth >= 1024.0` (Three-column `GridView` or centered constrained container `maxWidth: 1000px`)
- Dialogs: `ConstrainedBox(constraints: BoxConstraints(maxWidth: 540.0))`

## Code Layout
- `01_mvc_pattern/`: `android/`, `ios/`, `lib/l10n/`, `lib/views/`, `lib/controllers/`, `lib/models/`, `test/`
- `02_mvp_pattern/`: `android/`, `ios/`, `lib/l10n/`, `lib/views/`, `lib/presenters/`, `lib/models/`, `test/`
- `03_mvvm_pattern/`: `android/`, `ios/`, `lib/l10n/`, `lib/views/`, `lib/viewmodels/`, `lib/models/`, `test/`
- `04_mvi_pattern/`: `android/`, `ios/`, `lib/l10n/`, `lib/views/`, `lib/mvi/`, `lib/models/`, `test/`
- `05_redux_pattern/`: `android/`, `ios/`, `lib/l10n/`, `lib/views/`, `lib/redux/`, `lib/models/`, `test/`
- `06_viper_pattern/`: `android/`, `ios/`, `lib/l10n/`, `lib/view/`, `lib/presenter/`, `lib/interactor/`, `lib/entity/`, `lib/router/`, `test/`
- `07_clean_architecture/`: `android/`, `ios/`, `lib/l10n/`, `lib/features/`, `lib/core/`, `test/`
- `08_repository_pattern/`: `android/`, `ios/`, `lib/l10n/`, `lib/views/`, `lib/repositories/`, `lib/datasources/`, `lib/models/`, `test/`
- `09_modular_pattern/`: `android/`, `ios/`, `lib/l10n/`, `lib/modules/`, `lib/core/`, `test/`
- `sharping/08_repository_pattern/`: `android/`, `ios/`, `lib/l10n/`, `lib/presentation/`, `lib/domain/`, `lib/data/`, `lib/core/`, `test/`
