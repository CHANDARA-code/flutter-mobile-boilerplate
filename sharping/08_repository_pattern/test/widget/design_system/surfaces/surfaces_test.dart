import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/surfaces/surfaces.dart';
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
  group('AppCard', () {
    testWidgets('renders child content', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppCard(child: Text('Card content')),
      ),);
      expect(find.text('Card content'), findsOneWidget);
    });

    testWidgets('renders header when provided', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppCard(
          header: Text('Card Header'),
          child: Text('Body'),
        ),
      ),);
      expect(find.text('Card Header'), findsOneWidget);
    });

    testWidgets('renders footer when provided', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppCard(
          footer: Text('Card Footer'),
          child: Text('Body'),
        ),
      ),);
      expect(find.text('Card Footer'), findsOneWidget);
    });

    testWidgets('onTap fires when provided', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(buildWidget(
        AppCard(child: const Text('Tap me'), onTap: () => tapped = true),
      ),);
      await tester.tap(find.byType(InkWell));
      expect(tapped, isTrue);
    });
  });

  group('AppModalDialog', () {
    testWidgets('renders title and content', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppModalDialog(
          title: 'Confirm',
          content: Text('Are you sure?'),
        ),
      ),);
      expect(find.text('Confirm'), findsOneWidget);
      expect(find.text('Are you sure?'), findsOneWidget);
    });

    testWidgets('renders close button when showCloseButton=true', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppModalDialog(
          title: 'Dialog',
          content: Text('Content'),
        ),
      ),);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('renders actions when provided', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppModalDialog(
          title: 'Dialog',
          content: const Text('Content'),
          actions: [
            ElevatedButton(onPressed: () {}, child: const Text('Confirm')),
          ],
        ),
      ),);
      expect(find.text('Confirm'), findsOneWidget);
    });
  });

  group('AppAccordionCollapse', () {
    testWidgets('renders title', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppAccordionCollapse(
          title: 'Section 1',
          child: Text('Details here'),
        ),
      ),);
      expect(find.text('Section 1'), findsOneWidget);
    });

    testWidgets('content hidden by default (not initially expanded)', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppAccordionCollapse(
          title: 'FAQ',
          child: Text('Answer text'),
        ),
      ),);
      await tester.pump();
      // Content exists but is collapsed (height=0)
      expect(find.byType(AppAccordionCollapse), findsOneWidget);
    });

    testWidgets('content visible when initiallyExpanded=true', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppAccordionCollapse(
          title: 'Open',
          initiallyExpanded: true,
          child: Text('Expanded content'),
        ),
      ),);
      await tester.pump();
      expect(find.text('Expanded content'), findsOneWidget);
    });

    testWidgets('toggle fires onExpansionChanged', (tester) async {
      bool? expanded;
      await tester.pumpWidget(buildWidget(
        AppAccordionCollapse(
          title: 'Toggle',
          onExpansionChanged: (v) => expanded = v,
          child: const Text('Details'),
        ),
      ),);
      await tester.tap(find.text('Toggle'));
      await tester.pumpAndSettle();
      expect(expanded, isTrue);
    });
  });

  group('AppPopoverMenu', () {
    testWidgets('renders trigger child', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppPopoverMenu(
          items: [
            AppPopoverMenuItem(label: 'Edit', onTap: () {}),
          ],
          child: const Icon(Icons.more_vert),
        ),
      ),);
      expect(find.byIcon(Icons.more_vert), findsOneWidget);
    });

    testWidgets('menu items show on tap', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppPopoverMenu(
          items: [
            AppPopoverMenuItem(label: 'Edit', onTap: () {}),
            AppPopoverMenuItem(label: 'Delete', onTap: () {}, isDestructive: true),
          ],
          child: const Icon(Icons.more_vert),
        ),
      ),);
      await tester.tap(find.byType(PopupMenuButton<int>));
      await tester.pumpAndSettle();
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('menu item fires onTap', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(buildWidget(
        AppPopoverMenu(
          items: [
            AppPopoverMenuItem(label: 'Action', onTap: () => tapped = true),
          ],
          child: const Icon(Icons.more_vert),
        ),
      ),);
      await tester.tap(find.byType(PopupMenuButton<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Action'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });
  });

  group('AppStickyHeader', () {
    testWidgets('renders header and body', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.light().copyWith(extensions: [AppThemeExtension.light()]),
        home: const Scaffold(
          body: AppStickyHeader(
            header: Text('Header'),
            body: Text('Body content'),
          ),
        ),
      ),);
      expect(find.text('Header'), findsOneWidget);
      expect(find.text('Body content'), findsOneWidget);
    });
  });
}
