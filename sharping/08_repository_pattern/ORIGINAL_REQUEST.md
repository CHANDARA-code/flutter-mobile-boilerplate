# Original User Request

## Initial Request — 2026-08-22T15:02:39Z

Sharpen the enterprise design system in /Users/chandara-dgc/Downloads/mobile_biolerplate/sharping/08_repository_pattern by implementing bundled local font assets for English (en), Khmer (km), and Chinese (zh), locale-adaptive typography, centralized motion & haptic tokens, a global toast overlay service, and interactive 1-click Dart code snippet copying in the Showcase Gallery.

Working directory: /Users/chandara-dgc/Downloads/mobile_biolerplate/sharping/08_repository_pattern
Integrity mode: benchmark

## Requirements

### R1. Bundled Local Font Assets & pubspec.yaml
- Set up bundled local font asset files in assets/fonts/:
  - English (en): Inter / Roboto (Regular, Medium, SemiBold, Bold)
  - Khmer (km): Kantumruy Pro / Battambang (Regular, Medium, SemiBold, Bold) supporting clean diacritic stacks
  - Chinese (zh): Noto Sans SC (Regular, Medium, Bold) supporting Simplified Chinese CJK glyphs
- Declare font families explicitly in pubspec.yaml under flutter: fonts:.

### R2. Locale-Aware AppTypography & Fallbacks
- Configure AppTypography text styles with multi-script fontFamilyFallback chains: ['Inter', 'KantumruyPro', 'NotoSansSC', 'Roboto', 'sans-serif'].
- Provide AppTypography.forLocale(Locale locale) to dynamically adjust script-specific line-heights (e.g. 1.55 for Khmer script diacritics) and letter spacing.

### R3. Chinese (zh) Localization Integration
- Add lib/l10n/app_zh.arb providing complete Chinese translations for all existing keys.
- Update l10n.yaml and regenerate AppLocalizations supporting [Locale('en'), Locale('km'), Locale('zh')].
- Add a 3-way language switcher (EN / KM / ZH) on both the Showcase and main feed app bar.

### R4. Motion & Haptic Tokens (AppMotion & AppHaptics)
- Motion Tokens (AppMotion): Define standard duration tokens (AppDurations.fast 150ms, normal 250ms, slow 400ms) and curve tokens (AppCurves.emphasized, AppCurves.decelerate, AppCurves.spring). Refactor transitions, bottom sheets, and accordions to consume them.
- Haptic Tokens (AppHaptics): Provide native platform haptic feedback wrappers (selection(), light(), success(), error()) on interactive controls (switches, buttons, sliders, pull-to-refresh).

### R5. Global Overlay Toast Manager & Showcase "Copy Code"
- Global Toast Manager (AppToast): Overlay service capable of presenting animated success/warning/error toasts from ViewModels/repositories without requiring a direct BuildContext.
- Showcase "Copy Code" Action: Add a 1-click "Copy Dart Code" / "View Snippet" action on each component in the Showcase Screen to copy production-ready widget invocation code to clipboard.

### R6. Automated Testing & Verification
- Add unit and widget tests covering font family resolution, Chinese localization, motion tokens, haptic triggers, and global overlay presentation.
- Ensure 100% test pass rate on flutter test and 0 issues on dart analyze.

## Acceptance Criteria

### Fonts & Multi-Language
- [ ] Font assets present in assets/fonts/ and registered in pubspec.yaml.
- [ ] AppTypography resolves fonts across EN, KM, and ZH without glyph clipping or missing-glyph boxes.
- [ ] Chinese localization fully operational with dynamic language switching.

### UI Polish & Enterprise Features
- [ ] Centralized AppMotion and AppHaptics tokens integrated into components.
- [ ] Global AppToast overlay works seamlessly across screens.
- [ ] Showcase screen provides 1-click code copying for all 54 components.

### Quality & Audit
- [ ] 100% test execution pass rate on flutter test.
- [ ] 0 issues reported by dart analyze.
- [ ] Clean Git commit with all new assets and code changes tracked.
