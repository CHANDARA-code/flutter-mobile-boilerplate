import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/components.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme_extension.dart';

void main() {
  group('Design System Smoke Tests', () {
    testWidgets('Renders button and badge smoke test', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light().copyWith(
            extensions: [AppThemeExtension.light()],
          ),
          home: const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(label: 'Click me'),
                  SizedBox(height: 8),
                  AppBadge(label: 'Active', variant: AppBadgeVariant.success),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Click me'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
    });
  });
}

