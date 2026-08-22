import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/foundations/app_stack_box.dart';
import 'package:repository_pattern/core/design_system/tokens/app_radius.dart';
import '../../../helpers/design_system_test_helpers.dart';

void main() {
  group('AppStackBox Widget Tests', () {
    testWidgets('renders children in layer order', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppStackBox(
          children: [
            Text('Layer 1 (Bottom)'),
            Text('Layer 2 (Top)'),
          ],
        ),
      );

      expect(find.text('Layer 1 (Bottom)'), findsOneWidget);
      expect(find.text('Layer 2 (Top)'), findsOneWidget);
    });

    testWidgets('renders BackdropFilter when blurRadius > 0', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppStackBox(
          blurRadius: 15.0,
          children: [
            Text('Under blur'),
          ],
        ),
      );

      expect(find.byType(BackdropFilter), findsOneWidget);
    });

    testWidgets('omits BackdropFilter when blurRadius is null or 0', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppStackBox(
          blurRadius: 0.0,
          children: [
            Text('No blur'),
          ],
        ),
      );

      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('renders overlay color scrim when overlayColor is provided', (tester) async {
      const scrimColor = Color(0x66000000);

      await tester.pumpDesignSystemWidget(
        const AppStackBox(
          overlayColor: scrimColor,
          children: [
            Text('Behind scrim'),
          ],
        ),
      );

      final coloredBoxFinder = find.descendant(
        of: find.byType(AppStackBox),
        matching: find.byWidgetPredicate((w) => w is ColoredBox && w.color == scrimColor),
      );
      expect(coloredBoxFinder, findsOneWidget);
    });

    testWidgets('AppStackBox.overlay factory layers background and overlay', (tester) async {
      await tester.pumpDesignSystemWidget(
        AppStackBox.overlay(
          background: const Text('Background Image'),
          overlay: const Text('Overlay Badge'),
        ),
      );

      expect(find.text('Background Image'), findsOneWidget);
      expect(find.text('Overlay Badge'), findsOneWidget);
    });

    testWidgets('AppStackBox.glass factory applies default blur', (tester) async {
      await tester.pumpDesignSystemWidget(
        AppStackBox.glass(
          children: const [Text('Glass Content')],
        ),
      );

      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.text('Glass Content'), findsOneWidget);
    });

    testWidgets('applies container decoration, borderRadius, border, and sizing', (tester) async {
      await tester.pumpDesignSystemWidget(
        AppStackBox(
          width: 200.0,
          height: 150.0,
          borderRadius: AppRadius.radiusMd,
          border: Border.all(color: Colors.blue, width: 2.0),
          children: const [Text('Decorated Stack')],
        ),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(AppStackBox),
          matching: find.byType(Container),
        ),
      );
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.borderRadius, AppRadius.radiusMd);
      expect(decoration.border, Border.all(color: Colors.blue, width: 2.0));
      expect(container.constraints?.minWidth, 200.0);
      expect(container.constraints?.minHeight, 150.0);
    });
  });
}
