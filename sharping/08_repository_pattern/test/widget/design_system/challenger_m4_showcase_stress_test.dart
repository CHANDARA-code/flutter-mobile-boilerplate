import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/showcase_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/models/showcase_category.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildShowcaseHarness({
    required ShowcaseViewModel showcaseVm,
    ThemeViewModel? themeVm,
    LocaleViewModel? localeVm,
    required Size surfaceSize,
    required TextScaler textScaler,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    final activeThemeVm =
        themeVm ?? (ThemeViewModel()..setThemeMode(themeMode));
    final activeLocaleVm = localeVm ?? (LocaleViewModel()..setLocale(locale));

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeViewModel>.value(value: activeThemeVm),
        ChangeNotifierProvider<ShowcaseViewModel>.value(value: showcaseVm),
        ChangeNotifierProvider<LocaleViewModel>.value(value: activeLocaleVm),
      ],
      child: Consumer2<ThemeViewModel, LocaleViewModel>(
        builder: (context, tvm, lvm, _) {
          return MediaQuery(
            data: MediaQueryData(
              size: surfaceSize,
              textScaler: textScaler,
            ),
            child: MaterialApp(
              locale: lvm.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: tvm.themeMode,
              home: const DesignSystemShowcaseScreen(),
            ),
          );
        },
      ),
    );
  }

  group(
      'Milestone 4 Empirical Challenge 1: Showcase 7 Categories x 3 Narrow Viewports x 1.40x Scaler',
      () {
    const narrowViewports = <String, Size>{
      '320x568 (iPhone SE 1st Gen)': Size(320.0, 568.0),
      '320x640 (Narrow Compact Android)': Size(320.0, 640.0),
      '280x653 (Ultra-Narrow Galaxy Z Flip Cover)': Size(280.0, 653.0),
    };

    const maxTextScaler = TextScaler.linear(1.40);

    for (final vpEntry in narrowViewports.entries) {
      final vpName = vpEntry.key;
      final surfaceSize = vpEntry.value;

      group('Viewport $vpName at 1.40x Text Scaler', () {
        for (final category in ShowcaseCategory.values) {
          testWidgets(
            'Tab [${category.id} - ${category.label}] (${category.componentCount} components) renders and scrolls with ZERO overflow',
            (WidgetTester tester) async {
              tester.view.physicalSize = surfaceSize;
              tester.view.devicePixelRatio = 1.0;
              addTearDown(tester.view.resetPhysicalSize);
              addTearDown(tester.view.resetDevicePixelRatio);

              final showcaseVm = ShowcaseViewModel()..setCategory(category);

              await tester.pumpWidget(
                buildShowcaseHarness(
                  showcaseVm: showcaseVm,
                  surfaceSize: surfaceSize,
                  textScaler: maxTextScaler,
                ),
              );
              await tester.pumpAndSettle();

              // Verify initial layout pass
              expect(find.text('Design System Showcase'), findsOneWidget);
              expect(tester.takeException(), isNull);

              // Find scrollable canvas
              final listFinder = find.byType(ListView);
              expect(listFinder, findsWidgets);

              // Perform deep scroll-down stress test
              for (int step = 0; step < 10; step++) {
                await tester.drag(listFinder.first, const Offset(0, -350));
                await tester.pump(const Duration(milliseconds: 50));
                final err = tester.takeException();
                if (err != null) {
                  debugPrint('ERROR AT SCROLL STEP $step:\n${err.toString()}');
                  for (final ro in tester.renderObjectList(find.byType(Flex))) {
                    if (ro is RenderFlex &&
                        ro.toString().contains('OVERFLOWING')) {
                      debugPrint(
                        'OVERFLOWING RENDERFLEX: ${ro.toStringDeep()}',
                      );
                    }
                  }
                }
                expect(err, isNull);
              }

              // Perform deep scroll-up stress test
              for (int step = 0; step < 10; step++) {
                await tester.drag(listFinder.first, const Offset(0, 350));
                await tester.pump(const Duration(milliseconds: 50));
                expect(tester.takeException(), isNull);
              }

              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
            },
          );
        }
      });
    }

    testWidgets(
      'Sequential interactive tab switching across all 7 layers at 280x653 x 1.40x scaler has ZERO overflow',
      (WidgetTester tester) async {
        const ultraNarrow = Size(280.0, 653.0);
        tester.view.physicalSize = ultraNarrow;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final showcaseVm = ShowcaseViewModel();
        await tester.pumpWidget(
          buildShowcaseHarness(
            showcaseVm: showcaseVm,
            surfaceSize: ultraNarrow,
            textScaler: maxTextScaler,
          ),
        );
        await tester.pumpAndSettle();

        int totalVerifiedComponents = 0;

        for (int i = 0; i < ShowcaseCategory.values.length; i++) {
          final cat = ShowcaseCategory.values[i];
          showcaseVm.setCategoryIndex(i);
          await tester.pumpAndSettle();

          expect(showcaseVm.selectedCategoryIndex, equals(i));
          expect(find.textContaining('Layer ${i + 1}:'), findsOneWidget);
          totalVerifiedComponents += cat.componentCount;

          // Scroll a bit inside this tab
          await tester.drag(find.byType(ListView).first, const Offset(0, -250));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        expect(totalVerifiedComponents, equals(54));
      },
    );

    testWidgets(
      'Multi-Script (Khmer km, Chinese zh) Showcase Stress at 320x568 x 1.40x scaler has ZERO overflow',
      (WidgetTester tester) async {
        const size320 = Size(320.0, 568.0);
        tester.view.physicalSize = size320;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        for (final loc in [const Locale('km'), const Locale('zh')]) {
          for (final category in [
            ShowcaseCategory.atoms,
            ShowcaseCategory.inputs,
            ShowcaseCategory.surfaces,
          ]) {
            final showcaseVm = ShowcaseViewModel()..setCategory(category);
            await tester.pumpWidget(
              buildShowcaseHarness(
                showcaseVm: showcaseVm,
                surfaceSize: size320,
                textScaler: maxTextScaler,
                locale: loc,
              ),
            );
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);

            await tester.drag(
              find.byType(ListView).first,
              const Offset(0, -300),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        }
      },
    );

    testWidgets(
      'Dark Theme Showcase Stress at 320x640 x 1.40x scaler across all 7 tabs has ZERO overflow',
      (WidgetTester tester) async {
        const size320x640 = Size(320.0, 640.0);
        tester.view.physicalSize = size320x640;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final showcaseVm = ShowcaseViewModel();
        await tester.pumpWidget(
          buildShowcaseHarness(
            showcaseVm: showcaseVm,
            surfaceSize: size320x640,
            textScaler: maxTextScaler,
            themeMode: ThemeMode.dark,
          ),
        );
        await tester.pumpAndSettle();

        for (int i = 0; i < ShowcaseCategory.values.length; i++) {
          showcaseVm.setCategoryIndex(i);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
