import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/app_button.dart';
import 'package:repository_pattern/core/design_system/components/app_text_field.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';

void main() {
  group('Design System Visual Widget Tests', () {
    testWidgets('Renders AppButton light theme correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: AppButton(
                label: 'Primary Action',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Primary Action'), findsOneWidget);
    });

    testWidgets('Renders AppButton dark theme correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Center(
              child: AppButton(
                label: 'Dark Action',
                variant: AppButtonVariant.secondary,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Dark Action'), findsOneWidget);
    });

    testWidgets('Renders AppTextField correctly', (tester) async {
      final controller = TextEditingController(text: 'Design System Token');
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: AppTextField(
                controller: controller,
                labelText: 'Username',
              ),
            ),
          ),
        ),
      );

      expect(find.text('Design System Token'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
    });
  });
}
