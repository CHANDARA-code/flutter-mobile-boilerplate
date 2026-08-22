import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/foundations/app_aspect_ratio_container.dart';
import 'package:repository_pattern/core/design_system/tokens/app_radius.dart';
import '../../../helpers/design_system_test_helpers.dart';

void main() {
  group('AppAspectRatioContainer Widget Tests', () {
    testWidgets('renders custom aspect ratio', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppAspectRatioContainer(
          aspectRatio: 2.0,
          child: Text('Custom Ratio'),
        ),
      );

      final aspectRatioWidget = tester.widget<AspectRatio>(find.byType(AspectRatio));
      expect(aspectRatioWidget.aspectRatio, 2.0);
      expect(find.text('Custom Ratio'), findsOneWidget);
    });

    testWidgets('preset constructors produce exact aspect ratios', (tester) async {
      // Square (1:1)
      await tester.pumpDesignSystemWidget(
        const AppAspectRatioContainer.square(
          child: Text('Square'),
        ),
      );
      var aspectRatioWidget = tester.widget<AspectRatio>(find.byType(AspectRatio));
      expect(aspectRatioWidget.aspectRatio, 1.0);

      // Video (16:9)
      await tester.pumpDesignSystemWidget(
        const AppAspectRatioContainer.video(
          child: Text('Video'),
        ),
      );
      aspectRatioWidget = tester.widget<AspectRatio>(find.byType(AspectRatio));
      expect(aspectRatioWidget.aspectRatio, closeTo(16.0 / 9.0, 0.001));

      // Photo (4:3)
      await tester.pumpDesignSystemWidget(
        const AppAspectRatioContainer.photo(
          child: Text('Photo'),
        ),
      );
      aspectRatioWidget = tester.widget<AspectRatio>(find.byType(AspectRatio));
      expect(aspectRatioWidget.aspectRatio, closeTo(4.0 / 3.0, 0.001));

      // Portrait (9:16)
      await tester.pumpDesignSystemWidget(
        const AppAspectRatioContainer.portrait(
          child: Text('Portrait'),
        ),
      );
      aspectRatioWidget = tester.widget<AspectRatio>(find.byType(AspectRatio));
      expect(aspectRatioWidget.aspectRatio, closeTo(9.0 / 16.0, 0.001));
    });

    testWidgets('applies min/max width and height constraints', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppAspectRatioContainer(
          aspectRatio: 16 / 9,
          minWidth: 100.0,
          maxWidth: 400.0,
          minHeight: 50.0,
          maxHeight: 250.0,
          child: Text('Constrained Content'),
        ),
      );

      final constrainedBox = tester.widget<ConstrainedBox>(
        find.descendant(
          of: find.byType(AppAspectRatioContainer),
          matching: find.byType(ConstrainedBox),
        ),
      );
      expect(constrainedBox.constraints.minWidth, 100.0);
      expect(constrainedBox.constraints.maxWidth, 400.0);
      expect(constrainedBox.constraints.minHeight, 50.0);
      expect(constrainedBox.constraints.maxHeight, 250.0);
    });

    testWidgets('applies borderRadius and clipBehavior', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppAspectRatioContainer.square(
          borderRadius: AppRadius.radiusLg,
          clipBehavior: Clip.antiAlias,
          child: Text('Rounded Aspect Ratio'),
        ),
      );

      final clipRRect = tester.widget<ClipRRect>(find.byType(ClipRRect));
      expect(clipRRect.borderRadius, AppRadius.radiusLg);
      expect(clipRRect.clipBehavior, Clip.antiAlias);
    });

    testWidgets('applies alignment', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppAspectRatioContainer.square(
          alignment: Alignment.bottomRight,
          child: Text('Aligned Content'),
        ),
      );

      final align = tester.widget<Align>(
        find.descendant(
          of: find.byType(AppAspectRatioContainer),
          matching: find.byType(Align),
        ),
      );
      expect(align.alignment, Alignment.bottomRight);
    });

    testWidgets('zero or negative aspect ratio falls back safely to 1.0', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppAspectRatioContainer(
          aspectRatio: 0.0,
          child: Text('Zero Ratio'),
        ),
      );

      final aspectRatioWidget = tester.widget<AspectRatio>(find.byType(AspectRatio));
      expect(aspectRatioWidget.aspectRatio, 1.0);
    });
  });
}
