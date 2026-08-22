import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/foundations/app_safe_area_wrapper.dart';
import '../../../helpers/design_system_test_helpers.dart';

void main() {
  group('AppSafeAreaWrapper Widget Tests', () {
    testWidgets('renders child within standard full SafeArea', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSafeAreaWrapper(
          child: Text('Content inside safe area'),
        ),
      );

      expect(find.text('Content inside safe area'), findsOneWidget);
      final safeArea = tester.widget<SafeArea>(find.byType(SafeArea));
      expect(safeArea.top, isTrue);
      expect(safeArea.bottom, isTrue);
      expect(safeArea.left, isTrue);
      expect(safeArea.right, isTrue);
      expect(safeArea.minimum, EdgeInsets.zero);
      expect(safeArea.maintainBottomViewPadding, isFalse);
    });

    testWidgets('AppSafeAreaWrapper.topOnly configures top edge exclusively', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSafeAreaWrapper.topOnly(
          child: Text('Top only content'),
        ),
      );

      final safeArea = tester.widget<SafeArea>(find.byType(SafeArea));
      expect(safeArea.top, isTrue);
      expect(safeArea.bottom, isFalse);
      expect(safeArea.left, isFalse);
      expect(safeArea.right, isFalse);
    });

    testWidgets('AppSafeAreaWrapper.bottomOnly configures bottom edge exclusively', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSafeAreaWrapper.bottomOnly(
          child: Text('Bottom only content'),
        ),
      );

      final safeArea = tester.widget<SafeArea>(find.byType(SafeArea));
      expect(safeArea.top, isFalse);
      expect(safeArea.bottom, isTrue);
      expect(safeArea.left, isFalse);
      expect(safeArea.right, isFalse);
    });

    testWidgets('AppSafeAreaWrapper.horizontalOnly configures left and right edges exclusively', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSafeAreaWrapper.horizontalOnly(
          child: Text('Horizontal only content'),
        ),
      );

      final safeArea = tester.widget<SafeArea>(find.byType(SafeArea));
      expect(safeArea.top, isFalse);
      expect(safeArea.bottom, isFalse);
      expect(safeArea.left, isTrue);
      expect(safeArea.right, isTrue);
    });

    testWidgets('passes minimum insets and maintainBottomViewPadding', (tester) async {
      const minInsets = EdgeInsets.all(16.0);

      await tester.pumpDesignSystemWidget(
        const AppSafeAreaWrapper(
          minimum: minInsets,
          maintainBottomViewPadding: true,
          child: Text('With min insets'),
        ),
      );

      final safeArea = tester.widget<SafeArea>(find.byType(SafeArea));
      expect(safeArea.minimum, minInsets);
      expect(safeArea.maintainBottomViewPadding, isTrue);
    });

    testWidgets('renders optional background color via ColoredBox', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppSafeAreaWrapper(
          backgroundColor: Colors.indigo,
          child: Text('Colored Safe Area'),
        ),
      );

      final coloredBoxFinder = find.descendant(
        of: find.byType(AppSafeAreaWrapper),
        matching: find.byWidgetPredicate((w) => w is ColoredBox && w.color == Colors.indigo),
      );
      expect(coloredBoxFinder, findsOneWidget);
    });
  });
}
