import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/app_badge.dart';
import 'package:repository_pattern/core/design_system/components/app_button.dart';
import 'package:repository_pattern/core/design_system/components/app_card.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/core/design_system/tokens/app_spacing.dart';

void main() {
  Widget buildComponentShowcase(ThemeData theme) {
    return MaterialApp(
      theme: theme,
      home: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppCard(
                  child: Text('Card Content with Atomic Tokens'),
                ),
                const SizedBox(height: AppSpacing.md),
                const Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    AppBadge(label: 'RAM (L1)', variant: AppBadgeVariant.ram),
                    AppBadge(label: 'Disk (L2)', variant: AppBadgeVariant.disk),
                    AppBadge(label: 'Cloud (L3)', variant: AppBadgeVariant.cloud),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(label: 'Primary Button', onPressed: () {}),
              ],
            ),
          ),
        ),
      ),
    );
  }

  group('Design System Golden & Visual Component Tests', () {
    testWidgets('renders Light Mode components correctly', (tester) async {
      await tester.pumpWidget(buildComponentShowcase(AppTheme.light));
      await tester.pumpAndSettle();

      expect(find.text('Card Content with Atomic Tokens'), findsOneWidget);
      expect(find.text('Primary Button'), findsOneWidget);
      expect(find.text('RAM (L1)'), findsOneWidget);
    });

    testWidgets('renders Dark Mode components correctly', (tester) async {
      await tester.pumpWidget(buildComponentShowcase(AppTheme.dark));
      await tester.pumpAndSettle();

      expect(find.text('Card Content with Atomic Tokens'), findsOneWidget);
      expect(find.text('Primary Button'), findsOneWidget);
      expect(find.text('Cloud (L3)'), findsOneWidget);
    });
  });
}

