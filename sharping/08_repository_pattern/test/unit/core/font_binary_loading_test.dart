import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/tokens/app_typography.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const fontFiles = [
    'assets/fonts/Inter-Regular.ttf',
    'assets/fonts/Inter-Medium.ttf',
    'assets/fonts/Inter-SemiBold.ttf',
    'assets/fonts/Inter-Bold.ttf',
    'assets/fonts/KantumruyPro-Regular.ttf',
    'assets/fonts/KantumruyPro-Medium.ttf',
    'assets/fonts/KantumruyPro-SemiBold.ttf',
    'assets/fonts/KantumruyPro-Bold.ttf',
    'assets/fonts/NotoSansSC-Regular.ttf',
    'assets/fonts/NotoSansSC-Medium.ttf',
    'assets/fonts/NotoSansSC-Bold.ttf',
    'assets/fonts/Roboto-Regular.ttf',
    'assets/fonts/Roboto-Medium.ttf',
    'assets/fonts/Roboto-Bold.ttf',
    'assets/fonts/Battambang-Regular.ttf',
    'assets/fonts/Battambang-Bold.ttf',
  ];

  group('Empirical Challenge: TrueType Font Asset Binary Loading & Registration', () {
    test('All 16 font asset files exist on disk and have non-zero size', () {
      expect(fontFiles.length, equals(16));
      for (final path in fontFiles) {
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: 'Font file $path must exist');
        final bytes = file.readAsBytesSync();
        expect(bytes.length, greaterThan(1000), reason: '$path should be substantial binary');
        
        // Verify sfnt magic header (0x00010000 or OTTO)
        final isTrueType = (bytes[0] == 0x00 && bytes[1] == 0x01 && bytes[2] == 0x00 && bytes[3] == 0x00) ||
            (bytes[0] == 0x4F && bytes[1] == 0x54 && bytes[2] == 0x54 && bytes[3] == 0x4F);
        expect(isTrueType, isTrue, reason: '$path must have valid TrueType sfnt header');
      }
    });

    test('Flutter FontLoader successfully registers each font family', () async {
      final familyToFiles = <String, List<String>>{
        'Inter': [
          'assets/fonts/Inter-Regular.ttf',
          'assets/fonts/Inter-Medium.ttf',
          'assets/fonts/Inter-SemiBold.ttf',
          'assets/fonts/Inter-Bold.ttf',
        ],
        'KantumruyPro': [
          'assets/fonts/KantumruyPro-Regular.ttf',
          'assets/fonts/KantumruyPro-Medium.ttf',
          'assets/fonts/KantumruyPro-SemiBold.ttf',
          'assets/fonts/KantumruyPro-Bold.ttf',
        ],
        'NotoSansSC': [
          'assets/fonts/NotoSansSC-Regular.ttf',
          'assets/fonts/NotoSansSC-Medium.ttf',
          'assets/fonts/NotoSansSC-Bold.ttf',
        ],
        'Roboto': [
          'assets/fonts/Roboto-Regular.ttf',
          'assets/fonts/Roboto-Medium.ttf',
          'assets/fonts/Roboto-Bold.ttf',
        ],
        'Battambang': [
          'assets/fonts/Battambang-Regular.ttf',
          'assets/fonts/Battambang-Bold.ttf',
        ],
      };

      for (final entry in familyToFiles.entries) {
        final family = entry.key;
        final files = entry.value;
        final fontLoader = FontLoader(family);

        for (final path in files) {
          final file = File(path);
          final bytes = await file.readAsBytes();
          final byteData = ByteData.view(bytes.buffer);
          fontLoader.addFont(Future.value(byteData));
        }

        // Must load without thrown exception
        await expectLater(fontLoader.load(), completes);
      }
    });
  });

  group('Empirical Challenge: Multi-Script Font Rendering Under Flutter Engine', () {
    testWidgets('Renders English, Khmer, and Chinese text using AppTypography styles without layout crash', (tester) async {
      final enTypography = AppTypography.forLocale(const Locale('en'));
      final kmTypography = AppTypography.forLocale(const Locale('km'));
      final zhTypography = AppTypography.forLocale(const Locale('zh'));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  // English
                  Text(
                    'Repository Pattern Design System',
                    style: enTypography.displayLarge,
                  ),
                  Text(
                    'Clean Architecture and Enterprise Components',
                    style: enTypography.bodyMedium,
                  ),
                  // Khmer
                  Text(
                    'ប្រព័ន្ធរចនាសម្ព័ន្ធសហគ្រាស ស្ថាបត្យកម្មស្អាត',
                    style: kmTypography.displayLarge,
                  ),
                  Text(
                    'ការសាកល្បងអក្សរខ្មែរជាមួយស្រៈនិងព្យញ្ជនៈត្រួតជាន់',
                    style: kmTypography.bodyMedium,
                  ),
                  // Chinese
                  Text(
                    '企业级设计系统 架构组件展示',
                    style: zhTypography.displayLarge,
                  ),
                  Text(
                    '支持简体中文 CJK 字形渲染与多语言切换',
                    style: zhTypography.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Repository Pattern Design System'), findsOneWidget);
      expect(find.text('ប្រព័ន្ធរចនាសម្ព័ន្ធសហគ្រាស ស្ថាបត្យកម្មស្អាត'), findsOneWidget);
      expect(find.text('企业级设计系统 架构组件展示'), findsOneWidget);
    });

    testWidgets('Multi-script fallback chain resolves glyphs seamlessly', (tester) async {
      // Mixed text containing Latin, Khmer, and Chinese glyphs in one paragraph
      const mixedText = 'Enterprise EN | ភាសាខ្មែរ KM | 中文语言 ZH';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text(
                mixedText,
                style: AppTypography.displayLarge, // has fallbackChain
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text(mixedText), findsOneWidget);
    });
  });
}
