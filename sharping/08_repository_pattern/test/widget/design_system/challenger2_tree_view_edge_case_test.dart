import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/data_display/app_tree_view.dart';
import '../../helpers/design_system_test_helpers.dart';

void main() {
  group('Challenger 2 — AppTreeView Nested Node Mutation Adversarial Test', () {
    testWidgets('AppTreeView seamlessly expands and collapses nested parent nodes with const children without throwing UnsupportedError', (tester) async {
      // Construction with nested children as const list
      const nodes = [
        AppTreeNode<String>(
          label: 'Root Node',
          value: 'root',
          children: [
            AppTreeNode<String>(
              label: 'Nested Parent Node',
              value: 'nested_parent',
              children: [
                AppTreeNode<String>(label: 'Leaf Child', value: 'leaf'),
              ],
            ),
          ],
        ),
      ];

      String? tappedValue;
      await tester.pumpDesignSystemWidget(
        AppTreeView<String>(
          nodes: nodes,
          onNodeTap: (n) => tappedValue = n.value,
        ),
      );

      // 1. Root node is rendered initially; nested children are hidden
      expect(find.text('Root Node'), findsOneWidget);
      expect(find.text('Nested Parent Node'), findsNothing);
      expect(find.text('Leaf Child'), findsNothing);

      // 2. Expand Root node
      await tester.tap(find.text('Root Node'));
      await tester.pumpAndSettle();

      expect(tappedValue, 'root');
      expect(find.text('Nested Parent Node'), findsOneWidget);
      expect(find.text('Leaf Child'), findsNothing);

      // 3. Tap Nested Parent Node (in a const list)
      await tester.tap(find.text('Nested Parent Node'));
      await tester.pumpAndSettle();

      // Verify no exception was thrown and child is revealed
      expect(tester.takeException(), isNull);
      expect(tappedValue, 'nested_parent');
      expect(find.text('Leaf Child'), findsOneWidget);

      // 4. Tap Leaf Child
      await tester.tap(find.text('Leaf Child'));
      await tester.pumpAndSettle();
      expect(tappedValue, 'leaf');

      // 5. Collapse Nested Parent Node
      await tester.tap(find.text('Nested Parent Node'));
      await tester.pumpAndSettle();
      expect(find.text('Leaf Child'), findsNothing);

      // 6. Collapse Root Node
      await tester.tap(find.text('Root Node'));
      await tester.pumpAndSettle();
      expect(find.text('Nested Parent Node'), findsNothing);
    });

    testWidgets('AppTreeView respects initially expanded const nested nodes', (tester) async {
      const nodes = [
        AppTreeNode<String>(
          label: 'Level 0',
          value: 'l0',
          isExpanded: true,
          children: [
            AppTreeNode<String>(
              label: 'Level 1',
              value: 'l1',
              isExpanded: true,
              children: [
                AppTreeNode<String>(label: 'Level 2 Leaf', value: 'l2'),
              ],
            ),
          ],
        ),
      ];

      await tester.pumpDesignSystemWidget(
        const AppTreeView<String>(nodes: nodes),
      );

      expect(find.text('Level 0'), findsOneWidget);
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.text('Level 2 Leaf'), findsOneWidget);
    });
  });
}
