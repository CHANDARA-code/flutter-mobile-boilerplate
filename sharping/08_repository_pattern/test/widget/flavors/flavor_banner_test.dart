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

  group('FlavorBanner Widget Tests', () {
    testWidgets('renders DEV banner when configured for dev', (tester) async {
      FlavorConfig.initialize(
        flavor: AppFlavor.dev,
        env: const EnvDev(),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: FlavorBanner(
            child: Text('App Content'),
          ),
        ),
      );

      expect(find.byType(Banner), findsOneWidget);
      expect(find.text('DEV'), findsOneWidget);
      expect(find.text('App Content'), findsOneWidget);

      final bannerFinder = find.byType(Banner);
      final bannerWidget = tester.widget<Banner>(bannerFinder);
      expect(bannerWidget.color, const Color(0xFFE53935));
    });

    testWidgets('renders UAT banner when configured for uat', (tester) async {
      FlavorConfig.initialize(
        flavor: AppFlavor.uat,
        env: const EnvUat(),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: FlavorBanner(
            child: Text('App Content'),
          ),
        ),
      );

      expect(find.byType(Banner), findsOneWidget);
      expect(find.text('UAT'), findsOneWidget);

      final bannerWidget = tester.widget<Banner>(find.byType(Banner));
      expect(bannerWidget.color, const Color(0xFFFB8C00));
    });

    testWidgets('does not render banner in prod', (tester) async {
      FlavorConfig.initialize(
        flavor: AppFlavor.prod,
        env: const EnvProd(),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: FlavorBanner(
            child: Text('App Content'),
          ),
        ),
      );

      expect(find.byType(Banner), findsNothing);
      expect(find.text('App Content'), findsOneWidget);
    });

    testWidgets('does not render banner when uninitialized', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FlavorBanner(
            child: Text('App Content'),
          ),
        ),
      );

      expect(find.byType(Banner), findsNothing);
      expect(find.text('App Content'), findsOneWidget);
    });

    testWidgets('overrideShow and overrideFlavor work as expected', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FlavorBanner(
            overrideShow: true,
            overrideFlavor: AppFlavor.uat,
            child: Text('Override Content'),
          ),
        ),
      );

      expect(find.byType(Banner), findsOneWidget);
      expect(find.text('UAT'), findsOneWidget);
      expect(find.text('Override Content'), findsOneWidget);
    });

    testWidgets('FlavorBanner.builder integrates cleanly with MaterialApp', (tester) async {
      FlavorConfig.initialize(
        flavor: AppFlavor.dev,
        env: const EnvDev(),
      );

      await tester.pumpWidget(
        MaterialApp(
          builder: FlavorBanner.builder(),
          home: const Scaffold(
            body: Text('Home Screen'),
          ),
        ),
      );

      expect(find.byType(Banner), findsOneWidget);
      expect(find.text('DEV'), findsOneWidget);
      expect(find.text('Home Screen'), findsOneWidget);
    });
  });
}
