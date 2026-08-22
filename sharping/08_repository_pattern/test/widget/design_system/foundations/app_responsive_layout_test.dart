import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/foundations/app_responsive_layout.dart';
import '../../../helpers/design_system_test_helpers.dart';

void main() {
  group('AppResponsiveLayout Widget Tests', () {
    testWidgets('renders mobile widget on mobile breakpoint (< 768px)', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppResponsiveLayout(
          mobile: Text('Mobile View'),
          tablet: Text('Tablet View'),
          desktop: Text('Desktop View'),
        ),
        surfaceSize: TestBreakpoints.mobile,
      );

      expect(find.text('Mobile View'), findsOneWidget);
      expect(find.text('Tablet View'), findsNothing);
      expect(find.text('Desktop View'), findsNothing);
    });

    testWidgets('renders tablet widget on tablet breakpoint (768px - 1200px)', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppResponsiveLayout(
          mobile: Text('Mobile View'),
          tablet: Text('Tablet View'),
          desktop: Text('Desktop View'),
        ),
        surfaceSize: TestBreakpoints.tablet,
      );

      expect(find.text('Tablet View'), findsOneWidget);
      expect(find.text('Mobile View'), findsNothing);
      expect(find.text('Desktop View'), findsNothing);
    });

    testWidgets('renders desktop widget on desktop breakpoint (>= 1200px)', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppResponsiveLayout(
          mobile: Text('Mobile View'),
          tablet: Text('Tablet View'),
          desktop: Text('Desktop View'),
        ),
        surfaceSize: TestBreakpoints.desktop,
      );

      expect(find.text('Desktop View'), findsOneWidget);
      expect(find.text('Mobile View'), findsNothing);
      expect(find.text('Tablet View'), findsNothing);
    });

    testWidgets('falls back to mobile when tablet is omitted on tablet viewport', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppResponsiveLayout(
          mobile: Text('Fallback Mobile View'),
          desktop: Text('Desktop View'),
        ),
        surfaceSize: TestBreakpoints.tablet,
      );

      expect(find.text('Fallback Mobile View'), findsOneWidget);
      expect(find.text('Desktop View'), findsNothing);
    });

    testWidgets('falls back to tablet when desktop is omitted on desktop viewport', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppResponsiveLayout(
          mobile: Text('Mobile View'),
          tablet: Text('Fallback Tablet View'),
        ),
        surfaceSize: TestBreakpoints.desktop,
      );

      expect(find.text('Fallback Tablet View'), findsOneWidget);
      expect(find.text('Mobile View'), findsNothing);
    });

    testWidgets('falls back to mobile when both tablet and desktop are omitted on desktop viewport', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppResponsiveLayout(
          mobile: Text('Sole Mobile View'),
        ),
        surfaceSize: TestBreakpoints.desktop,
      );

      expect(find.text('Sole Mobile View'), findsOneWidget);
    });

    testWidgets('builder constructor provides correct constraints and deviceType', (tester) async {
      AppDeviceType? receivedType;
      BoxConstraints? receivedConstraints;

      await tester.pumpDesignSystemWidget(
        AppResponsiveLayout.builder(
          builder: (context, constraints, deviceType) {
            receivedType = deviceType;
            receivedConstraints = constraints;
            return Text('Builder Type: ${deviceType.name}');
          },
        ),
        surfaceSize: TestBreakpoints.tablet,
      );

      expect(find.text('Builder Type: tablet'), findsOneWidget);
      expect(receivedType, AppDeviceType.tablet);
      expect(receivedConstraints?.maxWidth, 834.0);
    });

    testWidgets('dynamically re-renders across viewport size adjustments', (tester) async {
      await tester.pumpDesignSystemWidget(
        const AppResponsiveLayout(
          mobile: Text('Mobile View'),
          tablet: Text('Tablet View'),
          desktop: Text('Desktop View'),
        ),
        surfaceSize: TestBreakpoints.mobile,
      );
      expect(find.text('Mobile View'), findsOneWidget);

      // Transition to Tablet
      tester.view.physicalSize = TestBreakpoints.tablet;
      await tester.pump();
      expect(find.text('Tablet View'), findsOneWidget);
      expect(find.text('Mobile View'), findsNothing);

      // Transition to Desktop
      tester.view.physicalSize = TestBreakpoints.desktop;
      await tester.pump();
      expect(find.text('Desktop View'), findsOneWidget);
      expect(find.text('Tablet View'), findsNothing);
    });

    testWidgets('static helpers evaluate correctly across breakpoints', (tester) async {
      bool? isMobileResult;
      bool? isTabletResult;
      bool? isDesktopResult;
      AppDeviceType? deviceTypeResult;
      String? valueResult;

      Widget buildProbe() {
        return Builder(
          builder: (context) {
            isMobileResult = AppResponsiveLayout.isMobile(context);
            isTabletResult = AppResponsiveLayout.isTablet(context);
            isDesktopResult = AppResponsiveLayout.isDesktop(context);
            deviceTypeResult = AppResponsiveLayout.deviceType(context);
            valueResult = AppResponsiveLayout.value<String>(
              context: context,
              mobile: 'val-mobile',
              tablet: 'val-tablet',
              desktop: 'val-desktop',
            );
            return const SizedBox();
          },
        );
      }

      // Mobile check
      await tester.pumpDesignSystemWidget(buildProbe(), surfaceSize: TestBreakpoints.mobile);
      expect(isMobileResult, isTrue);
      expect(isTabletResult, isFalse);
      expect(isDesktopResult, isFalse);
      expect(deviceTypeResult, AppDeviceType.mobile);
      expect(valueResult, 'val-mobile');

      // Tablet check
      await tester.pumpDesignSystemWidget(buildProbe(), surfaceSize: TestBreakpoints.tablet);
      expect(isMobileResult, isFalse);
      expect(isTabletResult, isTrue);
      expect(isDesktopResult, isFalse);
      expect(deviceTypeResult, AppDeviceType.tablet);
      expect(valueResult, 'val-tablet');

      // Desktop check
      await tester.pumpDesignSystemWidget(buildProbe(), surfaceSize: TestBreakpoints.desktop);
      expect(isMobileResult, isFalse);
      expect(isTabletResult, isFalse);
      expect(isDesktopResult, isTrue);
      expect(deviceTypeResult, AppDeviceType.desktop);
      expect(valueResult, 'val-desktop');
    });
  });
}
