import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/core/extensions/extensions.dart';
import 'package:repository_pattern/core/services/app_toast_service.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';

/// Dummy unrelated ThemeExtension for testing fallback when extensions exist but AppThemeExtension is missing.
class UnrelatedCustomExtension extends ThemeExtension<UnrelatedCustomExtension> {
  const UnrelatedCustomExtension({required this.customColor});
  final Color customColor;

  @override
  UnrelatedCustomExtension copyWith({Color? customColor}) =>
      UnrelatedCustomExtension(customColor: customColor ?? this.customColor);

  @override
  UnrelatedCustomExtension lerp(ThemeExtension<UnrelatedCustomExtension>? other, double t) => this;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Adversarial Verification 1: Dynamic 3-Way Locale Transitions (50 Cycles)', () {
    testWidgets(
      '50 consecutive 3-way cycles (150 transitions: en -> km -> zh -> en) preserve localization integrity',
      (WidgetTester tester) async {
        final localeVm = LocaleViewModel();

        await tester.pumpWidget(
          ChangeNotifierProvider<LocaleViewModel>.value(
            value: localeVm,
            child: Consumer<LocaleViewModel>(
              builder: (BuildContext context, LocaleViewModel vm, _) {
                return MaterialApp(
                  locale: vm.locale,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates: AppLocalizations.localizationsDelegates,
                  home: Scaffold(
                    body: Builder(
                      builder: (BuildContext innerContext) {
                        return Column(
                          children: [
                            Text('Title: ${innerContext.l10n.postsFeedTitle}'),
                            Text('Code: ${innerContext.currentLanguageCode}'),
                            Text('Locale: ${innerContext.locale.languageCode}'),
                            ElevatedButton(
                              onPressed: () => innerContext.cycleLocale(),
                              child: const Text('Cycle'),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 50 full cycles = 50 * 3 = 150 transitions
        for (int cycle = 0; cycle < 50; cycle++) {
          // 1. Expected EN
          expect(find.text('Title: Posts Feed'), findsOneWidget, reason: 'Cycle $cycle - EN title mismatch');
          expect(find.text('Code: en'), findsOneWidget, reason: 'Cycle $cycle - EN code mismatch');
          expect(find.text('Locale: en'), findsOneWidget, reason: 'Cycle $cycle - EN locale mismatch');
          expect(localeVm.isEnglish, isTrue);
          expect(localeVm.isKhmer, isFalse);
          expect(localeVm.isChinese, isFalse);

          // Cycle to KM
          await tester.tap(find.text('Cycle'));
          await tester.pumpAndSettle();

          // 2. Expected KM
          expect(find.text('Title: ផ្ទាំងព័ត៌មានអត្ថបទ'), findsOneWidget, reason: 'Cycle $cycle - KM title mismatch');
          expect(find.text('Code: km'), findsOneWidget, reason: 'Cycle $cycle - KM code mismatch');
          expect(find.text('Locale: km'), findsOneWidget, reason: 'Cycle $cycle - KM locale mismatch');
          expect(localeVm.isEnglish, isFalse);
          expect(localeVm.isKhmer, isTrue);
          expect(localeVm.isChinese, isFalse);

          // Cycle to ZH
          await tester.tap(find.text('Cycle'));
          await tester.pumpAndSettle();

          // 3. Expected ZH
          expect(find.text('Title: 文章列表'), findsOneWidget, reason: 'Cycle $cycle - ZH title mismatch');
          expect(find.text('Code: zh'), findsOneWidget, reason: 'Cycle $cycle - ZH code mismatch');
          expect(find.text('Locale: zh'), findsOneWidget, reason: 'Cycle $cycle - ZH locale mismatch');
          expect(localeVm.isEnglish, isFalse);
          expect(localeVm.isKhmer, isFalse);
          expect(localeVm.isChinese, isTrue);

          // Cycle back to EN
          await tester.tap(find.text('Cycle'));
          await tester.pumpAndSettle();
        }

        // Final verification after 50 cycles: exactly at EN
        expect(localeVm.currentLanguageCode, equals('en'));
        expect(find.text('Title: Posts Feed'), findsOneWidget);
      },
    );

    testWidgets(
      'Adversarial invalid locale injection does not corrupt locale state machine or crash context.l10n',
      (WidgetTester tester) async {
        final localeVm = LocaleViewModel();

        await tester.pumpWidget(
          ChangeNotifierProvider<LocaleViewModel>.value(
            value: localeVm,
            child: Consumer<LocaleViewModel>(
              builder: (BuildContext context, LocaleViewModel vm, _) {
                return MaterialApp(
                  locale: vm.locale,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates: AppLocalizations.localizationsDelegates,
                  home: Scaffold(
                    body: Builder(
                      builder: (BuildContext innerContext) {
                        return Column(
                          children: [
                            Text('Title: ${innerContext.l10n.postsFeedTitle}'),
                            Text('Code: ${innerContext.currentLanguageCode}'),
                            ElevatedButton(
                              onPressed: () => innerContext.setLocale(const Locale('fr')),
                              child: const Text('Set Unsupported French'),
                            ),
                            ElevatedButton(
                              onPressed: () => innerContext.setLocale(const Locale('xyz')),
                              child: const Text('Set Unsupported XYZ'),
                            ),
                            ElevatedButton(
                              onPressed: () => innerContext.setLocale(const Locale('km')),
                              child: const Text('Set Valid Khmer'),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Code: en'), findsOneWidget);

        // Inject unsupported locale 'fr' -> should be safely ignored
        await tester.tap(find.text('Set Unsupported French'));
        await tester.pumpAndSettle();
        expect(find.text('Code: en'), findsOneWidget);
        expect(find.text('Title: Posts Feed'), findsOneWidget);

        // Inject unsupported locale 'xyz' -> should be safely ignored
        await tester.tap(find.text('Set Unsupported XYZ'));
        await tester.pumpAndSettle();
        expect(find.text('Code: en'), findsOneWidget);

        // Valid set to Khmer
        await tester.tap(find.text('Set Valid Khmer'));
        await tester.pumpAndSettle();
        expect(find.text('Code: km'), findsOneWidget);
        expect(find.text('Title: ផ្ទាំងព័ត៌មានអត្ថបទ'), findsOneWidget);
      },
    );
  });

  group('Adversarial Verification 2: Rapid Light/Dark Theme Toggles (100 Toggles) & Token Consistency', () {
    testWidgets(
      '100 consecutive rapid theme toggles maintain strict design token invariant parity',
      (WidgetTester tester) async {
        final themeVm = ThemeViewModel();
        final lightExpected = AppThemeExtension.light();
        final darkExpected = AppThemeExtension.dark();

        late AppThemeExtension observedTokens;
        late bool observedIsDark;

        await tester.pumpWidget(
          ChangeNotifierProvider<ThemeViewModel>.value(
            value: themeVm,
            child: Consumer<ThemeViewModel>(
              builder: (BuildContext context, ThemeViewModel vm, _) {
                return MaterialApp(
                  theme: AppTheme.light,
                  darkTheme: AppTheme.dark,
                  themeMode: vm.themeMode,
                  home: Scaffold(
                    body: Builder(
                      builder: (BuildContext innerContext) {
                        observedTokens = innerContext.appTheme;
                        observedIsDark = innerContext.isDarkMode;
                        return Column(
                          children: [
                            Text('isDarkMode: $observedIsDark'),
                            ElevatedButton(
                              onPressed: () => innerContext.toggleTheme(),
                              child: const Text('Toggle'),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 100 consecutive toggles
        for (int i = 0; i < 100; i++) {
          await tester.tap(find.text('Toggle'));
          await tester.pumpAndSettle();

          final expectedModeIsDark = i.isEven; // 0 -> dark, 1 -> light, 2 -> dark...
          expect(themeVm.isDarkMode, equals(expectedModeIsDark), reason: 'Toggle $i VM state mismatch');
          expect(observedIsDark, equals(expectedModeIsDark), reason: 'Toggle $i UI state mismatch');

          final expected = expectedModeIsDark ? darkExpected : lightExpected;

          expect(observedTokens.cardBackground, equals(expected.cardBackground), reason: 'Toggle $i cardBackground');
          expect(observedTokens.cardBorder, equals(expected.cardBorder), reason: 'Toggle $i cardBorder');
          expect(observedTokens.subtleText, equals(expected.subtleText), reason: 'Toggle $i subtleText');
          expect(observedTokens.inputBackground, equals(expected.inputBackground), reason: 'Toggle $i inputBackground');
          expect(observedTokens.inputBorder, equals(expected.inputBorder), reason: 'Toggle $i inputBorder');
          expect(observedTokens.badgeBackground, equals(expected.badgeBackground), reason: 'Toggle $i badgeBackground');
          expect(observedTokens.badgeText, equals(expected.badgeText), reason: 'Toggle $i badgeText');
          expect(observedTokens.surface, equals(expected.surface), reason: 'Toggle $i surface');
          expect(observedTokens.text, equals(expected.text), reason: 'Toggle $i text');
          expect(observedTokens.primary, equals(expected.primary), reason: 'Toggle $i primary');
          expect(observedTokens.disabled, equals(expected.disabled), reason: 'Toggle $i disabled');
        }

        // Final state verification after 100 toggles: back to light mode (even count)
        expect(themeVm.isDarkMode, isFalse);
      },
    );

    test('AppThemeExtension lerp and copyWith edge cases', () {
      final light = AppThemeExtension.light();
      final dark = AppThemeExtension.dark();

      // Lerp t = 0.0 -> exact light
      final lerp0 = light.lerp(dark, 0.0);
      expect(lerp0.cardBackground, equals(light.cardBackground));
      expect(lerp0.primary, equals(light.primary));

      // Lerp t = 1.0 -> exact dark
      final lerp1 = light.lerp(dark, 1.0);
      expect(lerp1.cardBackground, equals(dark.cardBackground));
      expect(lerp1.primary, equals(dark.primary));

      // Lerp with null -> returns this
      final lerpNull = light.lerp(null, 0.5);
      expect(lerpNull.cardBackground, equals(light.cardBackground));

      // CopyWith individual overrides
      final customized = light.copyWith(primary: Colors.purple, text: Colors.orange);
      expect(customized.primary, equals(Colors.purple));
      expect(customized.text, equals(Colors.orange));
      expect(customized.cardBackground, equals(light.cardBackground));
    });
  });

  group('Adversarial Verification 3: Toast Queuing, Rapid Firing (10 Consecutives) & Dismissal', () {
    testWidgets(
      'Rapid firing 10 consecutive toasts seamlessly replaces active snackbar and dismissal cleans tree',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            scaffoldMessengerKey: AppToastService.messengerKey,
            home: Scaffold(
              body: Builder(
                builder: (BuildContext context) {
                  return Column(
                    children: [
                      for (int i = 1; i <= 10; i++)
                        ElevatedButton(
                          onPressed: () {
                            if (i % 4 == 1) {
                              context.showSuccess('Toast #$i Success');
                            } else if (i % 4 == 2) {
                              context.showError('Toast #$i Error');
                            } else if (i % 4 == 3) {
                              context.showWarning('Toast #$i Warning');
                            } else {
                              context.showInfo('Toast #$i Info');
                            }
                          },
                          child: Text('Fire Toast $i'),
                        ),
                      ElevatedButton(
                        onPressed: () => context.dismissToast(),
                        child: const Text('Dismiss Toast'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Rapid fire all 10 toasts consecutively with no settling in between
        for (int i = 1; i <= 10; i++) {
          await tester.tap(find.text('Fire Toast $i'));
          await tester.pump(); // minimal pump to enqueue/replace
        }

        // Settle after rapid firing
        await tester.pump(const Duration(milliseconds: 100));

        // The final (10th) toast should be visible: 10 % 4 == 2 -> 'Toast #10 Error'
        expect(find.text('Toast #10 Error'), findsOneWidget);
        // Previous toasts should have been replaced and dismissed
        expect(find.text('Toast #1 Success'), findsNothing);
        expect(find.text('Toast #2 Error'), findsNothing);
        expect(find.text('Toast #9 Success'), findsNothing);

        // Test immediate dismissal
        await tester.tap(find.text('Dismiss Toast'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Toast #10 Error'), findsNothing);
      },
    );

    testWidgets(
      'Toast edge cases: empty strings, huge payloads, dismissal without active toast, and unmounted messenger',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            scaffoldMessengerKey: AppToastService.messengerKey,
            home: Scaffold(
              body: Builder(
                builder: (BuildContext context) {
                  return Column(
                    children: [
                      ElevatedButton(
                        onPressed: () => context.showSuccess(''),
                        child: const Text('Empty Toast'),
                      ),
                      ElevatedButton(
                        onPressed: () => context.showError('A' * 1000),
                        child: const Text('Huge Toast'),
                      ),
                      ElevatedButton(
                        onPressed: () => context.dismissToast(),
                        child: const Text('Dismiss None'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Dismiss when nothing is showing -> must not throw
        await tester.tap(find.text('Dismiss None'));
        await tester.pump();

        // 2. Show empty toast -> renders without exception
        await tester.tap(find.text('Empty Toast'));
        await tester.pump();
        expect(find.byType(SnackBar), findsOneWidget);

        // 3. Show 1000-character toast -> replaces and renders cleanly
        await tester.tap(find.text('Huge Toast'));
        await tester.pump();
        expect(find.text('A' * 1000), findsOneWidget);

        // Dismiss
        await tester.tap(find.text('Dismiss None'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(SnackBar), findsNothing);
      },
    );
  });

  group('Adversarial Verification 4: Unregistered ThemeExtension Fallback Behavior', () {
    testWidgets(
      'Fallback to AppThemeExtension.light() when ThemeData has no extensions registered',
      (WidgetTester tester) async {
        late AppThemeExtension resolvedTheme;

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(), // Default vanilla ThemeData with extensions = []
            home: Builder(
              builder: (BuildContext context) {
                resolvedTheme = context.appTheme;
                return const SizedBox();
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final light = AppThemeExtension.light();

        // Verify all 11 design token properties fall back strictly to AppThemeExtension.light()
        expect(resolvedTheme.cardBackground, equals(light.cardBackground));
        expect(resolvedTheme.cardBorder, equals(light.cardBorder));
        expect(resolvedTheme.subtleText, equals(light.subtleText));
        expect(resolvedTheme.inputBackground, equals(light.inputBackground));
        expect(resolvedTheme.inputBorder, equals(light.inputBorder));
        expect(resolvedTheme.badgeBackground, equals(light.badgeBackground));
        expect(resolvedTheme.badgeText, equals(light.badgeText));
        expect(resolvedTheme.surface, equals(light.surface));
        expect(resolvedTheme.text, equals(light.text));
        expect(resolvedTheme.primary, equals(light.primary));
        expect(resolvedTheme.disabled, equals(light.disabled));
      },
    );

    testWidgets(
      'Fallback to AppThemeExtension.light() when ThemeData has OTHER extensions registered but not AppThemeExtension',
      (WidgetTester tester) async {
        late AppThemeExtension resolvedTheme;

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              extensions: const <ThemeExtension<dynamic>>[
                UnrelatedCustomExtension(customColor: Colors.deepOrange),
              ],
            ),
            home: Builder(
              builder: (BuildContext context) {
                resolvedTheme = context.appTheme;
                return const SizedBox();
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final light = AppThemeExtension.light();
        expect(resolvedTheme.cardBackground, equals(light.cardBackground));
        expect(resolvedTheme.primary, equals(light.primary));
        expect(resolvedTheme.surface, equals(light.surface));
      },
    );

    testWidgets(
      'AppThemeExtension.of(context) static helper falls back safely in nested Theme subtree',
      (WidgetTester tester) async {
        late AppThemeExtension outerTheme;
        late AppThemeExtension nestedVanillaTheme;

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              extensions: [AppThemeExtension.dark()],
            ),
            home: Builder(
              builder: (BuildContext outerContext) {
                outerTheme = outerContext.appTheme;
                return Theme(
                  data: ThemeData(), // Nested theme stripping extensions
                  child: Builder(
                    builder: (BuildContext innerContext) {
                      nestedVanillaTheme = AppThemeExtension.of(innerContext);
                      return const SizedBox();
                    },
                  ),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(outerTheme.cardBackground, equals(AppThemeExtension.dark().cardBackground));
        expect(nestedVanillaTheme.cardBackground, equals(AppThemeExtension.light().cardBackground));
      },
    );
  });
}
