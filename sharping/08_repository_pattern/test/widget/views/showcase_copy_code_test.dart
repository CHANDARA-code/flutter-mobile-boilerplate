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
import 'package:repository_pattern/presentation/views/design_system_showcase_screen.dart';

import '../../helpers/design_system_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String? lastCopiedText;

  setUp(() {
    lastCopiedText = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall methodCall) async {
        if (methodCall.method == 'Clipboard.setData') {
          final args = methodCall.arguments as Map<dynamic, dynamic>?;
          lastCopiedText = args?['text'] as String?;
          return null;
        }
        if (methodCall.method == 'HapticFeedback.vibrate') {
          return null;
        }
        return null;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });

  Widget createShowcaseTestWidget({
    ShowcaseViewModel? showcaseVm,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeViewModel>(create: (_) => ThemeViewModel()),
        ChangeNotifierProvider<ShowcaseViewModel>.value(value: showcaseVm ?? ShowcaseViewModel()),
        ChangeNotifierProvider<LocaleViewModel>(create: (_) => LocaleViewModel()),
      ],
      child: MaterialApp(
        scaffoldMessengerKey: AppToastService.messengerKey,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.light,
        home: const DesignSystemShowcaseScreen(),
      ),
    );
  }

  group('Showcase 1-Click "Copy Dart Code" Widget Tests', () {
    testWidgets('ComponentPreviewCard renders copy button when codeSnippet is supplied', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: AppToastService.messengerKey,
          theme: AppTheme.light,
          home: const Scaffold(
            body: ComponentPreviewCard(
              title: 'AppButton',
              description: 'Primary, secondary, outline buttons',
              codeSnippet: ComponentSnippets.appButton,
              child: Text('Preview Child'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final copyBtn = find.byKey(const Key('btn_copy_appbutton'));
      expect(copyBtn, findsOneWidget);
      expect(find.byTooltip('Copy Dart Code'), findsOneWidget);

      await tester.tap(copyBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(lastCopiedText, isNotNull);
      expect(lastCopiedText, contains('AppButton('));
      expect(find.byType(AppToastContent), findsOneWidget);
      expect(find.text('Copied to clipboard!'), findsOneWidget);
    });

    testWidgets('ComponentPreviewCard omits copy button when codeSnippet is null or empty', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          scaffoldMessengerKey: AppToastService.messengerKey,
          theme: AppTheme.light,
          home: const Scaffold(
            body: ComponentPreviewCard(
              title: 'NoSnippetComponent',
              description: 'Component without snippet',
              child: Text('No Snippet Child'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final copyBtn = find.byKey(const Key('btn_copy_nosnippetcomponent'));
      expect(copyBtn, findsNothing);
    });

    testWidgets('copies Foundations component snippet and triggers toast in full showcase view', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel()..setCategory(ShowcaseCategory.foundations);
      await tester.pumpWidget(createShowcaseTestWidget(showcaseVm: showcaseVm));
      await tester.pumpAndSettle();

      final copyBtn = find.byKey(const Key('btn_copy_appresponsivelayout'));
      expect(copyBtn, findsOneWidget);

      await tester.tap(copyBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(lastCopiedText, isNotNull);
      expect(lastCopiedText, contains('AppResponsiveLayout('));
      expect(find.text('Copied to clipboard!'), findsOneWidget);
    });

    testWidgets('copies Atoms component snippet and triggers toast in Atoms layer', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel()..setCategory(ShowcaseCategory.atoms);
      await tester.pumpWidget(createShowcaseTestWidget(showcaseVm: showcaseVm));
      await tester.pumpAndSettle();

      final copyBtn = find.byKey(const Key('btn_copy_appbutton'));
      expect(copyBtn, findsOneWidget);

      await tester.tap(copyBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(lastCopiedText, isNotNull);
      expect(lastCopiedText, contains('AppButton('));
      expect(find.text('Copied to clipboard!'), findsOneWidget);
    });

    testWidgets('copies Inputs component snippet and triggers toast in Inputs layer', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel()..setCategory(ShowcaseCategory.inputs);
      await tester.pumpWidget(createShowcaseTestWidget(showcaseVm: showcaseVm));
      await tester.pumpAndSettle();

      final copyBtn = find.byKey(const Key('btn_copy_apptextfield'));
      expect(copyBtn, findsOneWidget);

      await tester.tap(copyBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(lastCopiedText, isNotNull);
      expect(lastCopiedText, contains('AppTextField('));
      expect(find.text('Copied to clipboard!'), findsOneWidget);
    });

    testWidgets('copies Navigation component snippet and triggers toast in Navigation layer', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel()..setCategory(ShowcaseCategory.navigation);
      await tester.pumpWidget(createShowcaseTestWidget(showcaseVm: showcaseVm));
      await tester.pumpAndSettle();

      final copyBtn = find.byKey(const Key('btn_copy_appsegmentedcontrol'));
      expect(copyBtn, findsOneWidget);

      await tester.tap(copyBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(lastCopiedText, isNotNull);
      expect(lastCopiedText, contains('AppSegmentedControl('));
      expect(find.text('Copied to clipboard!'), findsOneWidget);
    });

    testWidgets('copies Feedback component snippet and triggers toast in Feedback layer', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel()..setCategory(ShowcaseCategory.feedback);
      await tester.pumpWidget(createShowcaseTestWidget(showcaseVm: showcaseVm));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final copyBtn = find.byKey(const Key('btn_copy_apptoastsnackbar'));
      expect(copyBtn, findsOneWidget);

      await tester.tap(copyBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(lastCopiedText, isNotNull);
      expect(lastCopiedText, contains('AppToastSnackbar.show('));
      expect(find.text('Copied to clipboard!'), findsOneWidget);
    });

    testWidgets('copies Surfaces component snippet and triggers toast in Surfaces layer', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel()..setCategory(ShowcaseCategory.surfaces);
      await tester.pumpWidget(createShowcaseTestWidget(showcaseVm: showcaseVm));
      await tester.pumpAndSettle();

      final copyBtn = find.byKey(const Key('btn_copy_appcard'));
      expect(copyBtn, findsOneWidget);

      await tester.tap(copyBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(lastCopiedText, isNotNull);
      expect(lastCopiedText, contains('AppCard('));
      expect(find.text('Copied to clipboard!'), findsOneWidget);
    });

    testWidgets('copies Data Display component snippet and triggers toast in Data Display layer', (tester) async {
      tester.view.physicalSize = TestBreakpoints.desktop;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final showcaseVm = ShowcaseViewModel()..setCategory(ShowcaseCategory.dataDisplay);
      await tester.pumpWidget(createShowcaseTestWidget(showcaseVm: showcaseVm));
      await tester.pumpAndSettle();

      final copyBtn = find.byKey(const Key('btn_copy_appstattile'));
      expect(copyBtn, findsOneWidget);

      await tester.tap(copyBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(lastCopiedText, isNotNull);
      expect(lastCopiedText, contains('AppStatTile('));
      expect(find.text('Copied to clipboard!'), findsOneWidget);
    });
  });
}
