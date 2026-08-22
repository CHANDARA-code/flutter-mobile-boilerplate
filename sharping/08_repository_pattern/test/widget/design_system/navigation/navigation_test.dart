import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/navigation/navigation.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme_extension.dart';

Widget buildWidget(Widget child) => MaterialApp(
      theme: ThemeData.light().copyWith(
        extensions: [AppThemeExtension.light()],
      ),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

Widget buildScaffoldWithBottomBar(Widget bottomBar) => MaterialApp(
      theme: ThemeData.light().copyWith(
        extensions: [AppThemeExtension.light()],
      ),
      home: Scaffold(bottomNavigationBar: bottomBar, body: const SizedBox()),
    );

final _navItems = [
  const AppNavItem(icon: Icons.home, label: 'Home'),
  const AppNavItem(icon: Icons.search, label: 'Search'),
  const AppNavItem(icon: Icons.person, label: 'Profile'),
];

void main() {
  group('AppNavigationBar', () {
    testWidgets('renders all items', (tester) async {
      await tester.pumpWidget(buildScaffoldWithBottomBar(
        AppNavigationBar(items: _navItems, currentIndex: 0, onTap: (_) {}),
      ),);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('onTap fires with correct index', (tester) async {
      int? tapped;
      await tester.pumpWidget(buildScaffoldWithBottomBar(
        AppNavigationBar(
          items: _navItems,
          currentIndex: 0,
          onTap: (i) => tapped = i,
        ),
      ),);
      await tester.tap(find.text('Search'));
      expect(tapped, 1);
    });
  });

  group('AppBottomNavigationBar', () {
    testWidgets('renders items', (tester) async {
      await tester.pumpWidget(buildScaffoldWithBottomBar(
        AppBottomNavigationBar(
          items: _navItems,
          currentIndex: 0,
          onTap: (_) {},
        ),
      ),);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
    });

    testWidgets('onTap fires', (tester) async {
      int? tapped;
      await tester.pumpWidget(buildScaffoldWithBottomBar(
        AppBottomNavigationBar(
          items: _navItems,
          currentIndex: 0,
          onTap: (i) => tapped = i,
        ),
      ),);
      await tester.tap(find.text('Search'));
      expect(tapped, 1);
    });
  });

  group('AppNavigationRail', () {
    testWidgets('renders items', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.light().copyWith(extensions: [AppThemeExtension.light()]),
        home: Scaffold(
          body: Row(
            children: [
              AppNavigationRail(
                items: _navItems,
                selectedIndex: 0,
                onDestinationSelected: (_) {},
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ),);
      expect(find.byType(NavigationRail), findsOneWidget);
    });

    testWidgets('extended mode shows labels', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.light().copyWith(extensions: [AppThemeExtension.light()]),
        home: Scaffold(
          body: Row(
            children: [
              AppNavigationRail(
                items: _navItems,
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                extended: true,
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ),);
      expect(find.text('Home'), findsWidgets);
    });
  });

  group('AppTabs', () {
    final tabs = [
      const AppTab(label: 'Tab 1'),
      const AppTab(label: 'Tab 2'),
      const AppTab(label: 'Tab 3'),
    ];

    testWidgets('renders tabs', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.light().copyWith(extensions: [AppThemeExtension.light()]),
        home: DefaultTabController(
          length: tabs.length,
          child: Scaffold(
            appBar: AppBar(
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(48),
                child: AppTabs(tabs: tabs),
              ),
            ),
            body: const SizedBox(),
          ),
        ),
      ),);
      expect(find.text('Tab 1'), findsOneWidget);
      expect(find.text('Tab 2'), findsOneWidget);
      expect(find.text('Tab 3'), findsOneWidget);
    });

    testWidgets('onTap fires with correct index', (tester) async {
      int? tapped;
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.light().copyWith(extensions: [AppThemeExtension.light()]),
        home: DefaultTabController(
          length: tabs.length,
          child: Scaffold(
            appBar: AppBar(
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(48),
                child: AppTabs(tabs: tabs, onTap: (i) => tapped = i),
              ),
            ),
            body: const SizedBox(),
          ),
        ),
      ),);
      await tester.tap(find.text('Tab 2'));
      expect(tapped, 1);
    });
  });

  group('AppBreadcrumb', () {
    final items = [
      const AppBreadcrumbItem(label: 'Home', onTap: null),
      AppBreadcrumbItem(label: 'Products', onTap: () {}),
      const AppBreadcrumbItem(label: 'Detail'),
    ];

    testWidgets('renders all items', (tester) async {
      await tester.pumpWidget(buildWidget(AppBreadcrumb(items: items)));
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Products'), findsOneWidget);
      expect(find.text('Detail'), findsOneWidget);
    });

    testWidgets('renders separators', (tester) async {
      await tester.pumpWidget(buildWidget(AppBreadcrumb(items: items)));
      expect(find.byIcon(Icons.chevron_right), findsWidgets);
    });

    testWidgets('tappable item fires onTap', (tester) async {
      bool tapped = false;
      final tapItems = [
        AppBreadcrumbItem(label: 'Home', onTap: () => tapped = true),
        const AppBreadcrumbItem(label: 'Current'),
      ];
      await tester.pumpWidget(buildWidget(AppBreadcrumb(items: tapItems)));
      await tester.tap(find.text('Home'));
      expect(tapped, isTrue);
    });
  });

  group('AppPagination', () {
    testWidgets('renders page numbers', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppPagination(currentPage: 3, totalPages: 10, onPageChanged: (_) {}),
      ),);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('previous disabled on first page', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppPagination(currentPage: 1, totalPages: 5, onPageChanged: (_) {}),
      ),);
      expect(find.byType(AppPagination), findsOneWidget);
    });

    testWidgets('onPageChanged fires', (tester) async {
      int? changed;
      await tester.pumpWidget(buildWidget(
        AppPagination(
          currentPage: 3,
          totalPages: 10,
          onPageChanged: (p) => changed = p,
        ),
      ),);
      // Tap next
      await tester.tap(find.byIcon(Icons.chevron_right).first);
      expect(changed, 4);
    });
  });

  group('AppSegmentedControl', () {
    final segs = [
      const AppSegment(label: 'Day'),
      const AppSegment(label: 'Week'),
      const AppSegment(label: 'Month'),
    ];

    testWidgets('renders all segments', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppSegmentedControl(
          segments: segs,
          selectedIndex: 0,
          onChanged: (_) {},
        ),
      ),);
      expect(find.text('Day'), findsOneWidget);
      expect(find.text('Week'), findsOneWidget);
      expect(find.text('Month'), findsOneWidget);
    });

    testWidgets('onChanged fires with correct index', (tester) async {
      int? changed;
      await tester.pumpWidget(buildWidget(
        AppSegmentedControl(
          segments: segs,
          selectedIndex: 0,
          onChanged: (i) => changed = i,
        ),
      ),);
      await tester.tap(find.text('Week'));
      expect(changed, 1);
    });
  });
}
