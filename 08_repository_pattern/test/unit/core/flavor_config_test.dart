import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/env/app_env.dart';
import 'package:repository_pattern/core/env/env_dev.dart';
import 'package:repository_pattern/core/env/env_prod.dart';
import 'package:repository_pattern/core/env/env_uat.dart';
import 'package:repository_pattern/core/flavors/flavor_config.dart';

void main() {
  setUp(() {
    FlavorConfig.reset();
  });

  tearDown(() {
    FlavorConfig.reset();
  });

  group('FlavorConfig & AppFlavor Unit Tests', () {
    test('uninitialized access throws StateError with descriptive message', () {
      expect(FlavorConfig.isInitialized, isFalse);
      expect(
        () => FlavorConfig.instance,
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('FlavorConfig has not been initialized'),
          ),
        ),
      );
    });

    test('initialize dev flavor sets correct properties', () {
      const devEnv = EnvDev();
      final config = FlavorConfig.initialize(
        flavor: AppFlavor.dev,
        env: devEnv,
      );

      expect(FlavorConfig.isInitialized, isTrue);
      expect(config.flavor, AppFlavor.dev);
      expect(config.showBanner, isTrue);
      expect(config.bannerLocation, BannerLocation.topStart);
      expect(FlavorConfig.isDev, isTrue);
      expect(FlavorConfig.isUat, isFalse);
      expect(FlavorConfig.isProd, isFalse);
      expect(FlavorConfig.currentFlavor, AppFlavor.dev);
      expect(FlavorConfig.currentEnv, devEnv);
      expect(FlavorConfig.appTitle, devEnv.appTitle);
      expect(FlavorConfig.apiBaseUrl, devEnv.apiBaseUrl);
      expect(FlavorConfig.enableLogging, devEnv.enableHttpLogging);
    });

    test('initialize uat flavor sets correct properties', () {
      const uatEnv = EnvUat();
      final config = FlavorConfig.initialize(
        flavor: AppFlavor.uat,
        env: uatEnv,
      );

      expect(FlavorConfig.isInitialized, isTrue);
      expect(config.flavor, AppFlavor.uat);
      expect(config.showBanner, isTrue);
      expect(FlavorConfig.isDev, isFalse);
      expect(FlavorConfig.isUat, isTrue);
      expect(FlavorConfig.isProd, isFalse);
      expect(FlavorConfig.appTitle, 'Enterprise App (UAT)');
    });

    test('initialize prod flavor sets correct properties', () {
      const prodEnv = EnvProd();
      final config = FlavorConfig.initialize(
        flavor: AppFlavor.prod,
        env: prodEnv,
      );

      expect(FlavorConfig.isInitialized, isTrue);
      expect(config.flavor, AppFlavor.prod);
      expect(config.showBanner, isFalse);
      expect(FlavorConfig.isDev, isFalse);
      expect(FlavorConfig.isUat, isFalse);
      expect(FlavorConfig.isProd, isTrue);
      expect(FlavorConfig.appTitle, 'Enterprise App');
      expect(FlavorConfig.enableLogging, isFalse);
    });

    test('customShowBanner overrides default flavor banner visibility', () {
      FlavorConfig.initialize(
        flavor: AppFlavor.prod,
        env: const EnvProd(),
        showBanner: true,
      );
      expect(FlavorConfig.instance.showBanner, isTrue);

      FlavorConfig.initialize(
        flavor: AppFlavor.dev,
        env: const EnvDev(),
        showBanner: false,
      );
      expect(FlavorConfig.instance.showBanner, isFalse);
    });

    test('customValues map stores and returns custom config values', () {
      final config = FlavorConfig.initialize(
        flavor: AppFlavor.dev,
        env: const EnvDev(),
        customValues: const {'feature_flag_x': true, 'max_retries': 5},
      );

      expect(config.customValues['feature_flag_x'], isTrue);
      expect(config.customValues['max_retries'], 5);
      expect(config.customValues['non_existent'], isNull);
    });

    test('reset clears singleton instance', () {
      FlavorConfig.initialize(
        flavor: AppFlavor.dev,
        env: const EnvDev(),
      );
      expect(FlavorConfig.isInitialized, isTrue);

      FlavorConfig.reset();

      expect(FlavorConfig.isInitialized, isFalse);
      expect(() => FlavorConfig.instance, throwsA(isA<StateError>()));
    });

    test('AppFlavor.fromString parses valid and invalid inputs correctly', () {
      expect(AppFlavor.fromString('dev'), AppFlavor.dev);
      expect(AppFlavor.fromString('DEV'), AppFlavor.dev);
      expect(AppFlavor.fromString('Dev'), AppFlavor.dev);
      expect(AppFlavor.fromString('uat'), AppFlavor.uat);
      expect(AppFlavor.fromString('UAT'), AppFlavor.uat);
      expect(AppFlavor.fromString('prod'), AppFlavor.prod);
      expect(AppFlavor.fromString('PROD'), AppFlavor.prod);
      expect(AppFlavor.fromString('unknown_flavor'), AppFlavor.dev);
      expect(AppFlavor.fromString(''), AppFlavor.dev);
      expect(AppFlavor.fromString(null), AppFlavor.dev);
    });

    test('AppFlavor banner attributes are properly defined', () {
      expect(AppFlavor.dev.bannerName, 'DEV');
      expect(AppFlavor.dev.bannerColor, const Color(0xFFE53935));
      expect(AppFlavor.dev.bannerTextColor, const Color(0xFFFFFFFF));

      expect(AppFlavor.uat.bannerName, 'UAT');
      expect(AppFlavor.uat.bannerColor, const Color(0xFFFB8C00));
      expect(AppFlavor.uat.bannerTextColor, const Color(0xFFFFFFFF));

      expect(AppFlavor.prod.bannerName, 'PROD');
      expect(AppFlavor.prod.bannerColor, const Color(0xFF43A047));
      expect(AppFlavor.prod.bannerTextColor, const Color(0xFFFFFFFF));
    });
  });
}
