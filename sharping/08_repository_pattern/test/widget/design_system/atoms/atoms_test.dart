import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/atoms/atoms.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme_extension.dart';

Widget buildWidget(Widget child) => MaterialApp(
      theme: ThemeData.light().copyWith(
        extensions: [AppThemeExtension.light()],
      ),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  group('AppIconButton', () {
    testWidgets('renders ghost variant by default', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppIconButton(icon: const Icon(Icons.add), onPressed: () {}),
      ),);
      expect(find.byType(AppIconButton), findsOneWidget);
    });

    testWidgets('filled variant renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppIconButton(
          icon: const Icon(Icons.add),
          variant: AppIconButtonVariant.filled,
          onPressed: () {},
        ),
      ),);
      expect(find.byType(AppIconButton), findsOneWidget);
    });

    testWidgets('outline variant renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppIconButton(
          icon: const Icon(Icons.add),
          variant: AppIconButtonVariant.outline,
          onPressed: () {},
        ),
      ),);
      expect(find.byType(AppIconButton), findsOneWidget);
    });

    testWidgets('sm size is 36x36', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppIconButton(
          icon: const Icon(Icons.add),
          size: AppIconButtonSize.sm,
          onPressed: () {},
        ),
      ),);
      final sz = tester.getSize(find.byType(SizedBox).first);
      expect(sz.width, 36.0);
      expect(sz.height, 36.0);
    });

    testWidgets('md size is 44x44', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppIconButton(icon: const Icon(Icons.add), onPressed: () {}),
      ),);
      final sz = tester.getSize(find.byType(SizedBox).first);
      expect(sz.width, 44.0);
      expect(sz.height, 44.0);
    });

    testWidgets('lg size is 52x52', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppIconButton(
          icon: const Icon(Icons.add),
          size: AppIconButtonSize.lg,
          onPressed: () {},
        ),
      ),);
      final sz = tester.getSize(find.byType(SizedBox).first);
      expect(sz.width, 52.0);
      expect(sz.height, 52.0);
    });

    testWidgets('disabled when onPressed is null', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppIconButton(icon: Icon(Icons.add)),
      ),);
      expect(find.byType(AppIconButton), findsOneWidget);
    });

    testWidgets('onPressed fires on tap', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(buildWidget(
        AppIconButton(icon: const Icon(Icons.add), onPressed: () => tapped = true),
      ),);
      await tester.tap(find.byType(InkWell));
      expect(tapped, isTrue);
    });

    testWidgets('tooltip shown when provided', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppIconButton(
          icon: const Icon(Icons.add),
          tooltip: 'Add item',
          onPressed: () {},
        ),
      ),);
      expect(find.byType(Tooltip), findsOneWidget);
    });
  });

  group('AppText', () {
    testWidgets('renders text content', (tester) async {
      await tester.pumpWidget(buildWidget(const AppText('Hello World')));
      expect(find.text('Hello World'), findsOneWidget);
    });

    testWidgets('displayLarge variant renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppText('Big Text', variant: AppTextVariant.displayLarge),
      ),);
      final text = tester.widget<Text>(find.byType(Text));
      expect(text.style?.fontSize, 32.0);
    });

    testWidgets('titleLarge variant renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppText('Title', variant: AppTextVariant.titleLarge),
      ),);
      final text = tester.widget<Text>(find.byType(Text));
      expect(text.style?.fontSize, 20.0);
    });

    testWidgets('bodySmall variant renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppText('Small', variant: AppTextVariant.bodySmall),
      ),);
      final text = tester.widget<Text>(find.byType(Text));
      expect(text.style?.fontSize, 12.0);
    });

    testWidgets('color override applied', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppText('Red', color: Colors.red),
      ),);
      final text = tester.widget<Text>(find.byType(Text));
      expect(text.style?.color, Colors.red);
    });

    testWidgets('maxLines applied', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppText('Long text', maxLines: 2),
      ),);
      final text = tester.widget<Text>(find.byType(Text));
      expect(text.maxLines, 2);
    });
  });

  group('AppAvatar', () {
    testWidgets('shows initials when no imageUrl', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppAvatar(initials: 'JD'),
      ),);
      expect(find.text('JD'), findsOneWidget);
    });

    testWidgets('truncates initials to 2 chars', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppAvatar(initials: 'John Doe'),
      ),);
      expect(find.text('JO'), findsOneWidget);
    });

    testWidgets('xs size renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppAvatar(initials: 'A', size: AppAvatarSize.xs),
      ),);
      expect(find.byType(AppAvatar), findsOneWidget);
    });

    testWidgets('xl size renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppAvatar(initials: 'A', size: AppAvatarSize.xl),
      ),);
      expect(find.byType(AppAvatar), findsOneWidget);
    });

    testWidgets('onTap fires', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(buildWidget(
        AppAvatar(initials: 'AB', onTap: () => tapped = true),
      ),);
      await tester.tap(find.byType(AppAvatar));
      expect(tapped, isTrue);
    });
  });

  group('AppChip', () {
    testWidgets('renders label', (tester) async {
      await tester.pumpWidget(buildWidget(const AppChip(label: 'React')));
      expect(find.text('React'), findsOneWidget);
    });

    testWidgets('filled variant renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppChip(label: 'Tag', variant: AppChipVariant.filled),
      ),);
      expect(find.byType(AppChip), findsOneWidget);
    });

    testWidgets('outlined variant renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppChip(label: 'Tag', variant: AppChipVariant.outlined),
      ),);
      expect(find.byType(AppChip), findsOneWidget);
    });

    testWidgets('onDeleted shows X icon', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppChip(label: 'Tag', onDeleted: () {}),
      ),);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('onSelected fires when tapped', (tester) async {
      bool? selected;
      await tester.pumpWidget(buildWidget(
        AppChip(label: 'Tag', onSelected: (v) => selected = v),
      ),);
      await tester.tap(find.byType(GestureDetector).first);
      expect(selected, isTrue);
    });

    testWidgets('selected=true initial state', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppChip(label: 'Tag', selected: true),
      ),);
      expect(find.byType(AppChip), findsOneWidget);
    });
  });

  group('AppStatusDot', () {
    testWidgets('online status renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppStatusDot(status: AppStatus.online),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(AppStatusDot), findsOneWidget);
    });

    testWidgets('offline status renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppStatusDot(status: AppStatus.offline),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(AppStatusDot), findsOneWidget);
    });

    testWidgets('pulse enabled renders without crash', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppStatusDot(status: AppStatus.online, showPulse: true),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(AppStatusDot), findsOneWidget);
    });

    testWidgets('custom size applied', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppStatusDot(status: AppStatus.busy, size: 16.0),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(AppStatusDot), findsOneWidget);
    });
  });

  group('AppIcon', () {
    testWidgets('renders icon', (tester) async {
      await tester.pumpWidget(buildWidget(const AppIcon(Icons.home)));
      expect(find.byIcon(Icons.home), findsOneWidget);
    });

    testWidgets('custom size applied', (tester) async {
      await tester.pumpWidget(buildWidget(const AppIcon(Icons.home, size: 32.0)));
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.size, 32.0);
    });

    testWidgets('custom color applied', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppIcon(Icons.home, color: Colors.red),
      ),);
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.color, Colors.red);
    });

    testWidgets('excludes semantics when no label', (tester) async {
      await tester.pumpWidget(buildWidget(const AppIcon(Icons.home)));
      expect(
        find.descendant(
          of: find.byType(AppIcon),
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
    });



    testWidgets('semantics label applied when provided', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppIcon(Icons.home, semanticsLabel: 'Home'),
      ),);
      expect(find.byType(Semantics), findsWidgets);
    });
  });
}
