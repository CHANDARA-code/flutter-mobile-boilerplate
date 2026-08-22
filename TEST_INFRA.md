# E2E Test Infra: Flutter Architecture Boilerplate

## Test Philosophy
- Multi-tier verification: Unit, Widget, Contract, Integration, and Regression testing across all 10 architecture patterns.
- Opaque-box component testing: Test responsive layout transitions across device viewports (360px to 3840px), dynamic localization switching (English <-> Khmer), and deterministic user interaction flows (tapping, search query filtering, theme toggle, and CRUD modals).
- 100% Test pass rate across all 10 projects.

## Feature Inventory
| # | Feature | Source (requirement) | Tier 1 (Unit) | Tier 2 (Widget) | Tier 3 (Contract/Integration) |
|---|---------|---------------------|:---:|:---:|:---:|
| 1 | Native Platform Runners | ORIGINAL_REQUEST §1 | - | - | ✓ |
| 2 | Localization (`en`, `km`) | ORIGINAL_REQUEST §2 | ✓ | ✓ | ✓ |
| 3 | Responsive Breakpoints | ORIGINAL_REQUEST §3 | - | ✓ | ✓ |
| 4 | Layer Isolation & CRUD Flows | ORIGINAL_REQUEST §4 | ✓ | ✓ | ✓ |
| 5 | Workspace Verification | ORIGINAL_REQUEST §5 | ✓ | ✓ | ✓ |

## Test Architecture
- Test Runner: `flutter test` executed inside each project directory (`01_mvc_pattern` through `09_modular_pattern` and `sharping/08_repository_pattern`).
- Widget Test Directory: `test/widget/` in each project.
- Test Structure:
  * `test/widget/responsive/`: Viewport resizing tests (`tester.view.physicalSize = Size(width, height)`) testing Mobile, Tablet, Desktop, and 4K viewports without layout overflow.
  * `test/widget/l10n/`: Localization tests validating English and Khmer string translations and reactive language switching.
  * `test/widget/`: Interaction flow tests for search filtering, item tapping, create post dialog, delete confirmation, and cache cascade reload.

## Coverage Goals
- 100% pass rate on `flutter test` across all 10 projects.
- Zero `RenderFlex` overflows on any tested viewport.
- 100% replacement of hardcoded strings with `AppLocalizations`.
