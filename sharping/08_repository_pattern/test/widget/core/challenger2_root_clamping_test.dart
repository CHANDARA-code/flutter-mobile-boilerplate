import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/app.dart';
import 'package:repository_pattern/core/design_system/components/app_button.dart';
import 'package:repository_pattern/core/design_system/components/app_dialog.dart';
import 'package:repository_pattern/core/design_system/components/atoms/app_text.dart';
import 'package:repository_pattern/core/design_system/components/forms/app_text_field.dart';
import 'package:repository_pattern/core/design_system/components/surfaces/app_bottom_sheet.dart';
import 'package:repository_pattern/core/extensions/context_extensions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Challenger 2 — Root Level MaterialApp Font Scale Clamping (Simulated Accessibility)', () {
    final testScales = <double, double>{
      0.30: 0.85, // Extreme underflow clamped to 0.85
      0.50: 0.85, // Underflow clamped to 0.85
      0.85: 0.85, // Lower boundary exact
      1.00: 1.00, // Standard scale
      1.20: 1.20, // Mid scale in range
      1.40: 1.40, // Upper boundary exact
      2.00: 1.40, // Overflow clamped to 1.40
      3.00: 1.40, // Extreme accessibility overflow clamped to 1.40
      5.00: 1.40, // Absurd accessibility overflow clamped to 1.40
    };

    for (final entry in testScales.entries) {
      final inputScale = entry.key;
      final expectedClamped = entry.value;

      testWidgets(
        'Simulated scale ${inputScale}x -> clamped to ${expectedClamped}x in RepositoryApp root',
        (tester) async {
          double? observedAmbientScale;
          double? observedContextScaleFactor;
          TextScaler? observedTextScaler;

          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(inputScale)),
              child: RepositoryApp(
                home: Builder(
                  builder: (context) {
                    observedAmbientScale = MediaQuery.textScalerOf(context).scale(1.0);
                    observedContextScaleFactor = context.textScaleFactor;
                    observedTextScaler = MediaQuery.textScalerOf(context);
                    return const Scaffold(
                      body: Text('Scale Check'),
                    );
                  },
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            observedAmbientScale,
            closeTo(expectedClamped, 0.0001),
            reason: 'Ambient MediaQuery textScaler must scale 1.0 to $expectedClamped for input $inputScale',
          );
          expect(
            observedContextScaleFactor,
            closeTo(expectedClamped, 0.0001),
            reason: 'context.textScaleFactor must return $expectedClamped for input $inputScale',
          );
          expect(
            observedTextScaler?.scale(16.0),
            closeTo(16.0 * expectedClamped, 0.001),
            reason: 'Text font size 16.0 must scale to ${16.0 * expectedClamped}',
          );
        },
      );
    }
  });

  group('Challenger 2 — Nested Widgets, Dialogs, and Bottom Sheets Clamping', () {
    testWidgets('Dialog rendered via showDialog / AppDialog respects clamped scaling at 3.0x scale', (
      tester,
    ) async {
      double? dialogScaleFactor;
      double? dialogContextScale;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(3.00)),
          child: RepositoryApp(
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        showDialog<void>(
                          context: context,
                          builder: (dialogContext) {
                            dialogScaleFactor = MediaQuery.textScalerOf(dialogContext).scale(1.0);
                            dialogContextScale = dialogContext.textScaleFactor;
                            return const AppDialog(
                              title: 'Dialog',
                              content: Text('Content'),
                            );
                          },
                        );
                      },
                      child: const Text('Open Dialog'),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Dialog'), findsOneWidget);
      expect(dialogScaleFactor, closeTo(1.40, 0.0001));
      expect(dialogContextScale, closeTo(1.40, 0.0001));

      final RenderBox titleBox = tester.renderObject(find.text('Dialog'));
      expect(titleBox.size.height, greaterThan(0));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Modal Bottom Sheet rendered via AppBottomSheet.show respects clamped scaling at 0.3x scale', (
      tester,
    ) async {
      double? sheetScaleFactor;
      double? sheetContextScale;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(0.30)),
          child: RepositoryApp(
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        AppBottomSheet.show<void>(
                          context,
                          title: 'Sheet Title',
                          child: Builder(
                            builder: (sheetCtx) {
                              sheetScaleFactor = MediaQuery.textScalerOf(sheetCtx).scale(1.0);
                              sheetContextScale = sheetCtx.textScaleFactor;
                              return const AppText('Inner Text');
                            },
                          ),
                        );
                      },
                      child: const Text('Open Sheet'),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Sheet Title'), findsOneWidget);
      expect(find.text('Inner Text'), findsOneWidget);
      expect(sheetScaleFactor, closeTo(0.85, 0.0001));
      expect(sheetContextScale, closeTo(0.85, 0.0001));
      expect(tester.takeException(), isNull);
    });
  });

  group('Challenger 2 — Atomic Components (AppText, AppTextField, AppButton) Rendering', () {
    testWidgets('AppText across all variants renders correctly under extreme 3.0x scale', (tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(3.00)),
          child: RepositoryApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText('Display Large Header', variant: AppTextVariant.displayLarge),
                    AppText('Title Large Subheader', variant: AppTextVariant.titleLarge),
                    AppText('Title Medium Section', variant: AppTextVariant.titleMedium),
                    AppText('Body Large Paragraph', variant: AppTextVariant.bodyLarge),
                    AppText('Body Medium Default', variant: AppTextVariant.bodyMedium),
                    AppText('Body Small Footnote', variant: AppTextVariant.bodySmall),
                    AppText('Label Small Micro', variant: AppTextVariant.labelSmall),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Display Large Header'), findsOneWidget);
      expect(find.text('Title Large Subheader'), findsOneWidget);
      expect(find.text('Title Medium Section'), findsOneWidget);
      expect(find.text('Body Large Paragraph'), findsOneWidget);
      expect(find.text('Body Medium Default'), findsOneWidget);
      expect(find.text('Body Small Footnote'), findsOneWidget);
      expect(find.text('Label Small Micro'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AppTextField and AppButton render without overflow under 1.4x scale at 320px width', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Input');

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.40),
          ),
          child: RepositoryApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    AppTextField(
                      controller: controller,
                      label: 'Username',
                      hint: 'Hint',
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: 'Save',
                      size: AppButtonSize.md,
                      onPressed: () {},
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'Cancel',
                      size: AppButtonSize.sm,
                      variant: AppButtonVariant.secondary,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Challenger 2 — context.textScaleFactor Contract & Provider Golden Rules', () {
    testWidgets('context.textScaleFactor operates without ViewModel subscriptions or state pollution', (
      tester,
    ) async {
      int buildCount = 0;
      late double scaleFactor;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.20)),
          child: RepositoryApp(
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  buildCount++;
                  scaleFactor = context.textScaleFactor;
                  return Text('Scale: $scaleFactor, Builds: $buildCount');
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(buildCount, equals(1));
      expect(scaleFactor, closeTo(1.20, 0.0001));
      expect(find.text('Scale: 1.2, Builds: 1'), findsOneWidget);
    });

    testWidgets('Dynamic accessibility textScaler mutations re-render with clamped scaling continuously', (
      tester,
    ) async {
      final mutatingScales = [0.20, 0.85, 1.10, 1.40, 2.50, 0.10, 3.50, 1.00];
      final expectedClamped = [0.85, 0.85, 1.10, 1.40, 1.40, 0.85, 1.40, 1.00];

      for (int i = 0; i < mutatingScales.length; i++) {
        final rawScale = mutatingScales[i];
        final expected = expectedClamped[i];

        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(rawScale)),
            child: RepositoryApp(
              home: Builder(
                builder: (context) {
                  return Scaffold(
                    body: Text('Active: ${context.textScaleFactor.toStringAsFixed(2)}'),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pump();

        expect(
          find.text('Active: ${expected.toStringAsFixed(2)}'),
          findsOneWidget,
          reason: 'Dynamic mutation step $i (raw: $rawScale) must clamp to $expected',
        );
      }
    });
  });
}
