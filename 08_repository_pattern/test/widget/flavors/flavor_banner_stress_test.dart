import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/env/env_dev.dart';
import 'package:repository_pattern/core/env/env_prod.dart';
import 'package:repository_pattern/core/env/env_uat.dart';
import 'package:repository_pattern/core/flavors/flavor_banner.dart';
import 'package:repository_pattern/core/flavors/flavor_config.dart';

void main() {
  setUp(() {
    FlavorConfig.reset();
  });

  tearDown(() {
    FlavorConfig.reset();
  });

  group('Challenge 1 - FlavorBanner Stress & Boundary Tests', () {
    // 1. Test across diverse screen viewports
    final testScreenSizes = <String, Size>{
      'Smartwatch (180x180)': const Size(180, 180),
      'Compact Mobile (320x480)': const Size(320, 480),
      'Standard Phone (390x844)': const Size(390, 844),
      'Large Tablet (1024x1366)': const Size(1024, 1366),
      '4K Display (3840x2160)': const Size(3840, 2160),
    };

    for (final entry in testScreenSizes.entries) {
      testWidgets('Renders properly without overflow on ${entry.key}', (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        FlavorConfig.initialize(
          flavor: AppFlavor.dev,
          env: const EnvDev(),
        );

        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            builder: FlavorBanner.builder(),
            home: Scaffold(
              body: Center(
                child: Text('Screen: ${entry.key}'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final bannerFinder = find.byType(Banner);
        expect(bannerFinder, findsOneWidget);
        final bannerWidget = tester.widget<Banner>(bannerFinder);
        expect(bannerWidget.message, 'DEV');
        expect(tester.takeException(), isNull);
      });
    }

    // 2. Test LTR vs RTL Directionalities
    testWidgets('Renders DEV banner in LTR and RTL directionalities correctly', (tester) async {
      // Test LTR
      FlavorConfig.initialize(
        flavor: AppFlavor.dev,
        env: const EnvDev(),
        bannerLocation: BannerLocation.topStart,
      );

      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: FlavorBanner(
            child: Text('LTR Content'),
          ),
        ),
      );
      final bannerFinder = find.byType(Banner);
      expect(bannerFinder, findsOneWidget);
      expect(tester.widget<Banner>(bannerFinder).message, 'DEV');

      // Test RTL
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: FlavorBanner(
            child: Text('RTL Content'),
          ),
        ),
      );
      expect(find.byType(Banner), findsOneWidget);
      expect(tester.widget<Banner>(find.byType(Banner)).message, 'DEV');
      expect(tester.takeException(), isNull);
    });

    // 3. Test Banner Locations (topStart, topEnd, bottomStart, bottomEnd)
    for (final loc in BannerLocation.values) {
      testWidgets('Renders at BannerLocation.${loc.name} without error', (tester) async {
        FlavorConfig.initialize(
          flavor: AppFlavor.uat,
          env: const EnvUat(),
          bannerLocation: loc,
        );

        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            builder: FlavorBanner.builder(),
            home: const Scaffold(
              body: Text('Location Test'),
            ),
          ),
        );

        final bannerFinder = find.byType(Banner);
        expect(bannerFinder, findsOneWidget);
        final bannerWidget = tester.widget<Banner>(bannerFinder);
        expect(bannerWidget.location, equals(loc));
      });
    }

    // 4. Test missing Directionality ancestor resilience
    testWidgets('FlavorBanner gracefully handles absence of ambient Directionality widget', (tester) async {
      FlavorConfig.initialize(
        flavor: AppFlavor.dev,
        env: const EnvDev(),
      );

      // Raw FlavorBanner without MaterialApp or Directionality ancestor
      await tester.pumpWidget(
        const FlavorBanner(
          child: Text('No Ambient Directionality'),
        ),
      );

      final bannerFinder = find.byType(Banner);
      expect(bannerFinder, findsOneWidget);
      expect(tester.widget<Banner>(bannerFinder).message, 'DEV');
      expect(tester.takeException(), isNull);
    });

    // 5. Test null child in builder
    testWidgets('FlavorBanner.builder handles null child gracefully with SizedBox.shrink', (tester) async {
      FlavorConfig.initialize(
        flavor: AppFlavor.dev,
        env: const EnvDev(),
      );

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          builder: FlavorBanner.builder(),
          home: const SizedBox.shrink(),
        ),
      );

      expect(find.byType(FlavorBanner), findsOneWidget);
    });

    // 6. Test all bootstrapping entrypoints configuration equivalence
    testWidgets('Bootstrapping configuration covers all flavors and overrides', (tester) async {
      // dev
      FlavorConfig.initialize(flavor: AppFlavor.dev, env: const EnvDev());
      expect(FlavorConfig.currentFlavor, AppFlavor.dev);
      expect(FlavorConfig.instance.showBanner, isTrue);

      // uat
      FlavorConfig.initialize(flavor: AppFlavor.uat, env: const EnvUat());
      expect(FlavorConfig.currentFlavor, AppFlavor.uat);
      expect(FlavorConfig.instance.showBanner, isTrue);

      // prod
      FlavorConfig.initialize(flavor: AppFlavor.prod, env: const EnvProd());
      expect(FlavorConfig.currentFlavor, AppFlavor.prod);
      expect(FlavorConfig.instance.showBanner, isFalse);
    });
  });
}
