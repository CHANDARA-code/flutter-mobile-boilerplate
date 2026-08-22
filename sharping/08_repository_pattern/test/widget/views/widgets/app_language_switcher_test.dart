import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/views/widgets/app_language_switcher.dart';

void main() {
  group('AppLanguageSwitcher Widget Tests', () {
    late LocaleViewModel localeViewModel;

    setUp(() {
      localeViewModel = LocaleViewModel();
    });

    Widget createTestWidget() {
      return ChangeNotifierProvider<LocaleViewModel>.value(
        value: localeViewModel,
        child: const MaterialApp(
          home: Scaffold(
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(56),
              child: SafeArea(
                child: Row(
                  children: [
                    AppLanguageSwitcher(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('renders language switcher icon button with tooltip', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final buttonFinder = find.byKey(const Key('btn_language_switcher'));
      expect(buttonFinder, findsOneWidget);
      expect(find.byIcon(Icons.language_rounded), findsOneWidget);
    });

    testWidgets('opens popup menu showing EN, KM, and ZH options on tap', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final buttonFinder = find.byKey(const Key('btn_language_switcher'));
      await tester.tap(buttonFinder);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('menu_locale_en')), findsOneWidget);
      expect(find.byKey(const Key('menu_locale_km')), findsOneWidget);
      expect(find.byKey(const Key('menu_locale_zh')), findsOneWidget);

      expect(find.text('English (EN)'), findsOneWidget);
      expect(find.text('ខ្មែរ (KM)'), findsOneWidget);
      expect(find.text('中文 (ZH)'), findsOneWidget);
    });

    testWidgets('selecting Khmer updates LocaleViewModel to km', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_language_switcher')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_locale_km')));
      await tester.pumpAndSettle();

      expect(localeViewModel.currentLanguageCode, equals('km'));
      expect(localeViewModel.isKhmer, isTrue);
    });

    testWidgets('selecting Chinese updates LocaleViewModel to zh', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_language_switcher')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_locale_zh')));
      await tester.pumpAndSettle();

      expect(localeViewModel.currentLanguageCode, equals('zh'));
      expect(localeViewModel.isChinese, isTrue);
    });
  });
}
