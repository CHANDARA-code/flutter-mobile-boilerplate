# E2E & Core Test Infra: BuildContext Extensions

## Test Philosophy
- Opaque-box and white-box verification of `BuildContext` extensions.
- Rigorous verification of Provider's Golden Rule:
  - `watch` and `select` register rebuild dependencies during `build()`.
  - `read` performs non-subscribing actions during event callbacks.
  - Fine-grained selectors isolate rebuilds so unrelated state mutations do not trigger rebuilds.

## Feature Inventory & Test Coverage Mapping
| # | Feature | Unit Test | Widget Test | Rebuild Isolation Test |
|---|---------|:---------:|:-----------:|:----------------------:|
| 1 | `context.l10n` | ✓ | ✓ | ✓ |
| 2 | `context.locale` | ✓ | ✓ | ✓ |
| 3 | `context.currentLanguageCode` | ✓ | ✓ | ✓ |
| 4 | `context.cycleLocale()` | ✓ | ✓ | N/A (Action) |
| 5 | `context.setLocale()` | ✓ | ✓ | N/A (Action) |
| 6 | `context.appTheme` | ✓ | ✓ | ✓ |
| 7 | `context.isDarkMode` | ✓ | ✓ | ✓ |
| 8 | `context.toggleTheme()` | ✓ | ✓ | N/A (Action) |
| 9 | `context.setThemeMode()` | ✓ | ✓ | N/A (Action) |
| 10 | `context.showSuccess()` | ✓ | ✓ | N/A (Toast) |
| 11 | `context.showError()` | ✓ | ✓ | N/A (Toast) |
| 12 | `context.showWarning()` | ✓ | ✓ | N/A (Toast) |
| 13 | `context.showInfo()` | ✓ | ✓ | N/A (Toast) |
| 14 | `context.selectPost<T>()` | ✓ | ✓ | ✓ |
| 15 | `context.isPostsLoading` | ✓ | ✓ | ✓ (Isolated) |
| 16 | `context.postCount` | ✓ | ✓ | ✓ (Isolated) |
| 17 | `context.postError` | ✓ | ✓ | ✓ (Isolated) |
| 18 | `context.refreshPosts()` | ✓ | ✓ | N/A (Action) |

## Test Architecture
- **Runner**: `flutter test`
- **Static Analysis**: `dart analyze lib/ test/`
- **Test File Locations**:
  - `test/unit/core/context_extensions_test.dart`
  - `test/widget/core/context_extensions_widget_test.dart`
- **Rebuild Tracking Harness**: `RebuildTrackerWidget<T>` with build counters to assert zero unnecessary rebuilds.

## Coverage Goals
- 100% test pass rate across all existing (612 tests) and new unit & widget tests.
- 0 analyzer errors and 0 analyzer warnings (with trailing commas strictly maintained).
