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
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppCard(
                child: Text('Card Content with Atomic Tokens'),
              ),
              const SizedBox(height: AppSpacing.md),
              const Row(
                children: [
                  AppBadge(label: 'RAM (L1)', variant: AppBadgeVariant.ram),
                  SizedBox(width: AppSpacing.sm),
                  AppBadge(label: 'Disk (L2)', variant: AppBadgeVariant.disk),
                  SizedBox(width: AppSpacing.sm),
                  AppBadge(label: 'Cloud (L3)', variant: AppBadgeVariant.cloud),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  AppButton(label: 'Primary', onPressed: () {}),
                  const SizedBox(width: AppSpacing.sm),
                  AppButton(label: 'Secondary', variant: AppButtonVariant.secondary, onPressed: () {}),
                  const SizedBox(width: AppSpacing.sm),
                  AppButton(label: 'Outline', variant: AppButtonVariant.outline, onPressed: () {}),
                ],
              ),
            ],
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
      expect(find.text('Primary'), findsOneWidget);
      expect(find.text('RAM (L1)'), findsOneWidget);
    });

    testWidgets('renders Dark Mode components correctly', (tester) async {
      await tester.pumpWidget(buildComponentShowcase(AppTheme.dark));
      await tester.pumpAndSettle();

      expect(find.text('Card Content with Atomic Tokens'), findsOneWidget);
      expect(find.text('Primary'), findsOneWidget);
      expect(find.text('Cloud (L3)'), findsOneWidget);
    });
  });
}
