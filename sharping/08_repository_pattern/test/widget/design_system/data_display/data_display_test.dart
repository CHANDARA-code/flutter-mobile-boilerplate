import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/data_display/data_display.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme_extension.dart';

Widget buildWidget(Widget child) => MaterialApp(
      theme: ThemeData.light().copyWith(
        extensions: [AppThemeExtension.light()],
      ),
      home: Scaffold(body: SingleChildScrollView(child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),),),
    );

void main() {
  group('AppDataTable', () {
    final columns = [
      AppDataColumn<Map<String, String>>(
        label: 'Name',
        cellBuilder: (row) => Text(row['name'] ?? ''),
      ),
      AppDataColumn<Map<String, String>>(
        label: 'Status',
        cellBuilder: (row) => Text(row['status'] ?? ''),
      ),
    ];

    final rows = [
      {'name': 'Alice', 'status': 'Active'},
      {'name': 'Bob', 'status': 'Inactive'},
    ];

    testWidgets('renders column headers', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppDataTable(columns: columns, rows: rows),
      ),);
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Status'), findsOneWidget);
    });

    testWidgets('renders row data', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppDataTable(columns: columns, rows: rows),
      ),);
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
    });

    testWidgets('shows empty state when no rows', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppDataTable(columns: columns, rows: const []),
      ),);
      expect(find.text('No data'), findsOneWidget);
    });

    testWidgets('onRowTap fires', (tester) async {
      Map<String, String>? tapped;
      await tester.pumpWidget(buildWidget(
        AppDataTable(
          columns: columns,
          rows: rows,
          onRowTap: (row) => tapped = row,
        ),
      ),);
      await tester.tap(find.text('Alice'));
      expect(tapped, rows.first);
    });
  });

  group('AppVirtualList', () {
    testWidgets('renders items', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppVirtualList<String>(
          items: const ['Apple', 'Banana', 'Cherry'],
          itemBuilder: (_, item, __) => Text(item),
          shrinkWrap: true,
        ),
      ),);
      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('Banana'), findsOneWidget);
    });

    testWidgets('shows empty widget when items is empty', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppVirtualList<String>(
          items: const [],
          itemBuilder: (_, item, __) => Text(item),
          emptyWidget: const Text('Nothing here'),
          shrinkWrap: true,
        ),
      ),);
      expect(find.text('Nothing here'), findsOneWidget);
    });

    testWidgets('shows loading widget when isLoading=true', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppVirtualList<String>(
          items: const [],
          itemBuilder: (_, item, __) => Text(item),
          isLoading: true,
          loadingWidget: const Text('Loading...'),
          shrinkWrap: true,
        ),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Loading...'), findsOneWidget);
    });
  });

  group('AppTooltip', () {
    testWidgets('renders child', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppTooltip(
          message: 'Helpful tip',
          child: Icon(Icons.info),
        ),
      ),);
      expect(find.byIcon(Icons.info), findsOneWidget);
    });

    testWidgets('Tooltip widget exists with correct message', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppTooltip(
          message: 'Click me',
          child: Text('Hover'),
        ),
      ),);
      final tooltip = tester.widget<Tooltip>(find.byType(Tooltip));
      expect(tooltip.message, 'Click me');
    });
  });

  group('AppCarouselSlider', () {
    testWidgets('renders items', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppCarouselSlider(
          items: [
            Text('Slide 1'),
            Text('Slide 2'),
            Text('Slide 3'),
          ],
        ),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(PageView), findsOneWidget);
    });

    testWidgets('shows indicators by default', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppCarouselSlider(
          items: [Text('A'), Text('B')],
        ),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      // Indicators are AnimatedContainers
      expect(find.byType(AnimatedContainer), findsWidgets);
    });

    testWidgets('single item hides arrows', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppCarouselSlider(items: [Text('Only')]),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byIcon(Icons.chevron_left), findsNothing);
    });
  });

  group('AppTreeView', () {
    final nodes = [
      const AppTreeNode<String>(
        label: 'Root',
        value: 'root',
        children: [
          AppTreeNode(label: 'Child 1', value: 'c1'),
          AppTreeNode(label: 'Child 2', value: 'c2'),
        ],
      ),
      const AppTreeNode(label: 'Leaf', value: 'leaf'),
    ];

    testWidgets('renders root nodes', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppTreeView<String>(nodes: nodes),
      ),);
      expect(find.text('Root'), findsOneWidget);
      expect(find.text('Leaf'), findsOneWidget);
    });

    testWidgets('children hidden until expanded', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppTreeView<String>(nodes: nodes),
      ),);
      expect(find.text('Child 1'), findsNothing);
    });

    testWidgets('children show after tap on parent', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppTreeView<String>(nodes: nodes),
      ),);
      await tester.tap(find.text('Root'));
      await tester.pump();
      expect(find.text('Child 1'), findsOneWidget);
    });

    testWidgets('onNodeTap fires', (tester) async {
      String? tapped;
      await tester.pumpWidget(buildWidget(
        AppTreeView<String>(
          nodes: nodes,
          onNodeTap: (n) => tapped = n.value,
        ),
      ),);
      await tester.tap(find.text('Leaf'));
      expect(tapped, 'leaf');
    });
  });

  group('AppStatTile', () {
    testWidgets('renders label and value', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppStatTile(label: 'Revenue', value: r'$12,500'),
      ),);
      expect(find.text('Revenue'), findsOneWidget);
      expect(find.text(r'$12,500'), findsOneWidget);
    });

    testWidgets('renders trend up icon', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppStatTile(
          label: 'Growth',
          value: '24%',
          trend: AppStatTrend.up,
          trendLabel: '+5%',
        ),
      ),);
      expect(find.byIcon(Icons.trending_up), findsOneWidget);
      expect(find.text('+5%'), findsOneWidget);
    });

    testWidgets('renders trend down icon', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppStatTile(
          label: 'Churn',
          value: '3%',
          trend: AppStatTrend.down,
        ),
      ),);
      expect(find.byIcon(Icons.trending_down), findsOneWidget);
    });

    testWidgets('icon renders when provided', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppStatTile(
          label: 'Users',
          value: '1,204',
          icon: Icons.people,
        ),
      ),);
      expect(find.byIcon(Icons.people), findsOneWidget);
    });

    testWidgets('onTap fires', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(buildWidget(
        AppStatTile(
          label: 'Click me',
          value: '42',
          onTap: () => tapped = true,
        ),
      ),);
      await tester.tap(find.byType(AppStatTile));
      expect(tapped, isTrue);
    });
  });
}
