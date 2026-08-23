import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/core/design_system/components/feedback/app_toast_snackbar.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/core/services/app_toast_service.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/showcase_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/data/component_snippets.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/models/showcase_category.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/widgets/component_preview_card.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/widgets/showcase_header.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Challenger 2 Empirical Verification: Component Snippets Catalog', () {
    test('All 54 snippets exist and match the expected 7 layers exact count',
        () {
      expect(ComponentSnippets.allSnippets.length, equals(54));

      final layer1Foundations = [
        'AppResponsiveLayout',
        'AppGrid',
        'AppSpacer',
        'AppDivider',
        'AppSafeAreaWrapper',
        'AppAspectRatioContainer',
        'AppStackBox',
        'AppSection',
      ];
      final layer2Atoms = [
        'AppButton',
        'AppIconButton',
        'AppText',
        'AppBadge',
        'AppAvatar',
        'AppChip',
        'AppStatusDot',
        'AppIcon',
      ];
      final layer3Inputs = [
        'AppTextField',
        'AppPasswordField',
        'AppTextArea',
        'AppCheckbox',
        'AppRadioGroup',
        'AppSwitch',
        'AppDropdownSelect',
        'AppSlider',
        'AppDatePickerField',
        'AppSearchInput',
      ];
      final layer4Navigation = [
        'AppSegmentedControl',
        'AppTabs',
        'AppBreadcrumb',
        'AppPagination',
        'AppNavigationBar',
        'AppBottomNavigationBar',
        'AppNavigationRail',
      ];
      final layer5Feedback = [
        'AppToastSnackbar',
        'AppProgressBar',
        'AppSpinner',
        'AppAlertBanner',
        'AppSkeletonLoader',
        'AppPulseIndicator',
        'AppEmptyStateView',
        'AppErrorStateView',
      ];
      final layer6Surfaces = [
        'AppCard',
        'AppModalDialog',
        'AppBottomSheet',
        'AppDrawerModal',
        'AppAccordionCollapse',
        'AppPopoverMenu',
        'AppStickyHeader',
      ];
      final layer7DataDisplay = [
        'AppStatTile',
        'AppDataTable',
        'AppCarouselSlider',
        'AppTreeView',
        'AppTooltip',
        'AppVirtualList',
      ];

      final allExpected = [
        ...layer1Foundations,
        ...layer2Atoms,
        ...layer3Inputs,
        ...layer4Navigation,
        ...layer5Feedback,
        ...layer6Surfaces,
        ...layer7DataDisplay,
      ];

      expect(allExpected.length, equals(54));

      for (final name in allExpected) {
        expect(
          ComponentSnippets.allSnippets.containsKey(name),
          isTrue,
          reason: 'Missing snippet key: $name',
        );
        final snippet = ComponentSnippets.allSnippets[name]!;
        expect(snippet.trim(), isNotEmpty,
            reason: 'Snippet for $name is empty',);
        expect(snippet.length, greaterThan(20),
            reason: 'Snippet for $name is too short',);
      }
    });

    test('All 54 snippets satisfy balanced delimiters syntax check', () {
      for (final entry in ComponentSnippets.allSnippets.entries) {
        final code = entry.value;
        int parens = 0;
        int braces = 0;
        int brackets = 0;
        bool inSingleQuote = false;
        bool inDoubleQuote = false;

        for (int i = 0; i < code.length; i++) {
          final char = code[i];
          if (char == "'" && !inDoubleQuote) {
            inSingleQuote = !inSingleQuote;
          } else if (char == '"' && !inSingleQuote) {
            inDoubleQuote = !inDoubleQuote;
          } else if (!inSingleQuote && !inDoubleQuote) {
            if (char == '(') parens++;
            if (char == ')') parens--;
            if (char == '{') braces++;
            if (char == '}') braces--;
            if (char == '[') brackets++;
            if (char == ']') brackets--;
          }
        }

        expect(
          parens,
          equals(0),
          reason: 'Unbalanced parentheses in snippet for ${entry.key}',
        );
        expect(
          braces,
          equals(0),
          reason: 'Unbalanced braces in snippet for ${entry.key}',
        );
        expect(
          brackets,
          equals(0),
          reason: 'Unbalanced brackets in snippet for ${entry.key}',
        );
      }
    });
  });

  group(
      'Challenger 2 Empirical Verification: AppToastService Context-Free Overlay',
      () {
    Widget buildTestApp() {
      return MaterialApp(
        scaffoldMessengerKey: AppToastService.messengerKey,
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () =>
                      AppToastService.showSuccess('Operation Succeeded!'),
                  child: const Text('Success'),
                ),
                ElevatedButton(
                  onPressed: () =>
                      AppToastService.showError('Operation Failed!'),
                  child: const Text('Error'),
                ),
                ElevatedButton(
                  onPressed: () =>
                      AppToastService.showWarning('Operation Warning!'),
                  child: const Text('Warning'),
                ),
                ElevatedButton(
                  onPressed: () => AppToastService.showInfo('Operation Info!'),
                  child: const Text('Info'),
                ),
                const ElevatedButton(
                  onPressed: AppToastService.dismiss,
                  child: Text('Dismiss'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    testWidgets(
        'AppToastService shows success toast with correct content and styling',
        (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      AppToastService.showSuccess('Record Saved');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AppToastContent), findsOneWidget);
      expect(find.text('Record Saved'), findsOneWidget);

      final contentWidget =
          tester.widget<AppToastContent>(find.byType(AppToastContent));
      expect(contentWidget.type, equals(AppToastType.success));
    });

    testWidgets(
        'AppToastService handles rapid sequential calls cleanly without stacking errors',
        (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      AppToastService.showInfo('Toast 1');
      await tester.pump();
      AppToastService.showWarning('Toast 2');
      await tester.pump();
      AppToastService.showError('Toast 3');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AppToastContent), findsOneWidget);
      expect(find.text('Toast 3'), findsOneWidget);
      expect(find.text('Toast 1'), findsNothing);

      AppToastService.dismiss();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(AppToastContent), findsNothing);
    });

    test(
        'AppToastService safely handles calls when messengerKey is not mounted',
        () {
      // In unit environment with unattached state:
      expect(() => AppToastService.showSuccess('No Crash Expected'),
          returnsNormally,);
      expect(() => AppToastService.showError('No Crash Expected'),
          returnsNormally,);
      expect(() => AppToastService.showWarning('No Crash Expected'),
          returnsNormally,);
      expect(
          () => AppToastService.showInfo('No Crash Expected'), returnsNormally,);
      expect(AppToastService.dismiss, returnsNormally);
    });
  });

  group(
      'Challenger 2 Empirical Verification: ComponentPreviewCard Clipboard & Haptics',
      () {
    String? copiedText;

    setUp(() {
      copiedText = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall methodCall) async {
          if (methodCall.method == 'Clipboard.setData') {
            final args = methodCall.arguments as Map<dynamic, dynamic>?;
            copiedText = args?['text'] as String?;
            return null;
          }
          return null;
        },
      );
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    testWidgets(
        'Tapping copy button writes snippet to clipboard and shows toast',
        (tester) async {
      const testSnippet = 'AppButton(label: "Test", onPressed: () {})';

      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: AppToastService.messengerKey,
          theme: AppTheme.light,
          home: const Scaffold(
            body: ComponentPreviewCard(
              title: 'AppButton',
              description: 'Primary button component',
              codeSnippet: testSnippet,
              child: Text('Button Preview'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final copyBtn = find.byKey(const Key('btn_copy_appbutton'));
      expect(copyBtn, findsOneWidget);

      await tester.tap(copyBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(copiedText, equals(testSnippet));
      expect(find.text('Copied to clipboard!'), findsOneWidget);
    });
  });

  group(
      'Challenger 2 Empirical Verification: Responsive Stress-Testing (320px Screen)',
      () {
    testWidgets(
        'ComponentPreviewCard renders cleanly at 320px narrow width without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320.0, 600.0);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: AppToastService.messengerKey,
          theme: AppTheme.light,
          home: Scaffold(
            body: ListView(
              children: [
                ComponentPreviewCard(
                  title:
                      'Extremely Long Component Title That Might Overflow Narrow Screens',
                  description:
                      'Detailed description explaining configuration parameters for this component in depth.',
                  badgeText: 'Experimental Feature',
                  codeSnippet: ComponentSnippets.appResponsiveLayout,
                  actions: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton(
                          onPressed: () {}, child: const Text('Action 1'),),
                      const SizedBox(width: 4),
                      ElevatedButton(
                          onPressed: () {}, child: const Text('Action 2'),),
                    ],
                  ),
                  child: const Text('Child Content'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.textContaining('Extremely Long'), findsOneWidget);
      expect(find.text('Copied to clipboard!'), findsNothing);
    });

    testWidgets(
        'ShowcaseHeader renders cleanly at 320px narrow width without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320.0, 600.0);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ThemeViewModel>(
                create: (_) => ThemeViewModel(),),
            ChangeNotifierProvider<ShowcaseViewModel>(
                create: (_) => ShowcaseViewModel(),),
            ChangeNotifierProvider<LocaleViewModel>(
                create: (_) => LocaleViewModel(),),
          ],
          child: MaterialApp(
            scaffoldMessengerKey: AppToastService.messengerKey,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light,
            home: Scaffold(
              body: ListView(
                children: const [
                  ShowcaseHeader(),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Design System Showcase'), findsOneWidget);
    });

    testWidgets(
        'Full Showcase renders all 7 categories at 320px mobile viewport without crash or overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320.0, 640.0);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final category in ShowcaseCategory.values) {
        final showcaseVm = ShowcaseViewModel()..setCategory(category);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<ThemeViewModel>(
                  create: (_) => ThemeViewModel(),),
              ChangeNotifierProvider<ShowcaseViewModel>.value(
                  value: showcaseVm,),
              ChangeNotifierProvider<LocaleViewModel>(
                  create: (_) => LocaleViewModel(),),
            ],
            child: MaterialApp(
              scaffoldMessengerKey: AppToastService.messengerKey,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light,
              home: const DesignSystemShowcaseScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          tester.takeException(),
          isNull,
          reason:
              'Category ${category.name} failed layout rendering at 320px width',
        );
      }
    });
  });
}
