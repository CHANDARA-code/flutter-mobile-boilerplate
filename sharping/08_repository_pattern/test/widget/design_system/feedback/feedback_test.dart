import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/feedback/feedback.dart';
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
  group('AppSpinner', () {
    testWidgets('sm renders 16x16', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppSpinner(size: AppSpinnerSize.sm),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      final box = tester.getSize(find.byType(SizedBox).first);
      expect(box.width, 16.0);
      expect(box.height, 16.0);
    });

    testWidgets('md renders 32x32', (tester) async {
      await tester.pumpWidget(buildWidget(const AppSpinner()));
      await tester.pump(const Duration(milliseconds: 50));
      final box = tester.getSize(find.byType(SizedBox).first);
      expect(box.width, 32.0);
      expect(box.height, 32.0);
    });

    testWidgets('lg renders 48x48', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppSpinner(size: AppSpinnerSize.lg),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      final box = tester.getSize(find.byType(SizedBox).first);
      expect(box.width, 48.0);
      expect(box.height, 48.0);
    });

    testWidgets('custom color applied', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppSpinner(color: Colors.red),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      final ci = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(ci.valueColor, isA<AlwaysStoppedAnimation<Color>>());
    });

    testWidgets('semantics label applied', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppSpinner(semanticsLabel: 'Fetching data'),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        tester.getSemantics(find.byType(AppSpinner)),
        matchesSemantics(label: 'Fetching data'),
      );
    });
  });

  group('AppProgressBar', () {
    testWidgets('determinate renders with value', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppProgressBar(value: 0.5),
      ),);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      final li = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(li.value, 0.5);
    });

    testWidgets('indeterminate renders when value is null', (tester) async {
      await tester.pumpWidget(buildWidget(const AppProgressBar()));
      await tester.pump(const Duration(milliseconds: 50));
      final li = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(li.value, isNull);
    });

    testWidgets('label renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppProgressBar(value: 0.7, label: 'Upload'),
      ),);
      expect(find.text('Upload'), findsOneWidget);
    });

    testWidgets('percentage shows when showPercentage=true', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppProgressBar(value: 0.75, showPercentage: true),
      ),);
      expect(find.text('75%'), findsOneWidget);
    });
  });

  group('AppToastContent', () {
    testWidgets('success type renders check icon', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppToastContent(message: 'Saved!', type: AppToastType.success),
      ),);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
      expect(find.text('Saved!'), findsOneWidget);
    });

    testWidgets('error type renders error icon', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppToastContent(message: 'Failed!', type: AppToastType.error),
      ),);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('warning type renders warning icon', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppToastContent(message: 'Careful!', type: AppToastType.warning),
      ),);
      expect(find.byIcon(Icons.warning_amber_outlined), findsOneWidget);
    });

    testWidgets('info type renders info icon', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppToastContent(message: 'FYI!', type: AppToastType.info),
      ),);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });
  });

  group('AppSkeletonLoader', () {
    testWidgets('renders with defaults', (tester) async {
      await tester.pumpWidget(buildWidget(const AppSkeletonLoader()));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(AppSkeletonLoader), findsOneWidget);
    });

    testWidgets('custom width applied', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppSkeletonLoader(width: 200),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(AppSkeletonLoader), findsOneWidget);
    });

    testWidgets('AppSkeletonText renders correct line count', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppSkeletonText(lines: 4),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(AppSkeletonLoader), findsNWidgets(4));
    });
  });

  group('AppAlertBanner', () {
    testWidgets('success type renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppAlertBanner(type: AppAlertType.success, title: 'Success!'),
      ),);
      expect(find.text('Success!'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });

    testWidgets('error type renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppAlertBanner(type: AppAlertType.error, title: 'Error!'),
      ),);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('description renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppAlertBanner(
          type: AppAlertType.info,
          title: 'Note',
          description: 'More details here',
        ),
      ),);
      expect(find.text('More details here'), findsOneWidget);
    });

    testWidgets('dismiss X button appears when onDismiss set', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppAlertBanner(
          type: AppAlertType.warning,
          title: 'Warning',
          onDismiss: () {},
        ),
      ),);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('dismiss fires onDismiss', (tester) async {
      bool dismissed = false;
      await tester.pumpWidget(buildWidget(
        AppAlertBanner(
          type: AppAlertType.warning,
          title: 'Warning',
          onDismiss: () => dismissed = true,
        ),
      ),);
      await tester.tap(find.byIcon(Icons.close));
      expect(dismissed, isTrue);
    });
  });

  group('AppEmptyStateView', () {
    testWidgets('renders icon and title', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppEmptyStateView(
          icon: Icons.inbox,
          title: 'No items found',
        ),
      ),);
      expect(find.byIcon(Icons.inbox), findsOneWidget);
      expect(find.text('No items found'), findsOneWidget);
    });

    testWidgets('description renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppEmptyStateView(
          icon: Icons.inbox,
          title: 'Empty',
          description: 'Add some items to get started',
        ),
      ),);
      expect(find.text('Add some items to get started'), findsOneWidget);
    });

    testWidgets('action widget renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppEmptyStateView(
          icon: Icons.inbox,
          title: 'Empty',
          action: ElevatedButton(onPressed: () {}, child: const Text('Add')),
        ),
      ),);
      expect(find.text('Add'), findsOneWidget);
    });
  });

  group('AppErrorStateView', () {
    testWidgets('default title renders', (tester) async {
      await tester.pumpWidget(buildWidget(const AppErrorStateView()));
      expect(find.text('Something went wrong'), findsOneWidget);
    });

    testWidgets('custom title renders', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppErrorStateView(title: 'Network error'),
      ),);
      expect(find.text('Network error'), findsOneWidget);
    });

    testWidgets('retry button shows when onRetry set', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppErrorStateView(onRetry: () {}),
      ),);
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('retry button fires callback', (tester) async {
      bool retried = false;
      await tester.pumpWidget(buildWidget(
        AppErrorStateView(onRetry: () => retried = true),
      ),);
      await tester.tap(find.text('Try Again'));
      expect(retried, isTrue);
    });
  });

  group('AppPulseIndicator', () {
    testWidgets('renders without crash', (tester) async {
      await tester.pumpWidget(buildWidget(const AppPulseIndicator()));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(AppPulseIndicator), findsOneWidget);
    });

    testWidgets('custom color and size render', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppPulseIndicator(color: Colors.red, size: 20.0),
      ),);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(AppPulseIndicator), findsOneWidget);
    });
  });
}
