import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/env/env_dev.dart';
import 'package:repository_pattern/core/env/env_prod.dart';
import 'package:repository_pattern/core/env/env_uat.dart';
import 'package:repository_pattern/core/flavors/flavor_config.dart';

void main() {
  group('Challenge 2 - Singleton & State Isolation Stress Tests', () {
    tearDown(() {
      FlavorConfig.reset();
    });

    test('Test A: Initializes dev flavor', () {
      FlavorConfig.initialize(flavor: AppFlavor.dev, env: const EnvDev());
      expect(FlavorConfig.isInitialized, isTrue);
      expect(FlavorConfig.currentFlavor, AppFlavor.dev);
    });

    test('Test B: Verify that unreset state would leak across tests without reset', () {
      // If previous test did not reset, FlavorConfig would still be initialized.
      // Here tearDown ensures isolation.
      expect(FlavorConfig.isInitialized, isFalse);
    });

    test('Rapid consecutive re-initializations overwrite state deterministically', () {
      for (int i = 0; i < 1000; i++) {
        final flavor = i % 3 == 0
            ? AppFlavor.dev
            : (i % 3 == 1 ? AppFlavor.uat : AppFlavor.prod);
        final env = i % 3 == 0
            ? const EnvDev()
            : (i % 3 == 1 ? const EnvUat() : const EnvProd());

        final config = FlavorConfig.initialize(
          flavor: flavor,
          env: env,
          customValues: {'iteration': i},
        );

        expect(FlavorConfig.isInitialized, isTrue);
        expect(config.flavor, flavor);
        expect(FlavorConfig.currentFlavor, flavor);
        expect(FlavorConfig.instance.customValues['iteration'], i);
      }
    });

    test('Simulated interleaved execution resets and isolates correctly', () {
      // Simulate 50 interleaved test runs
      for (int step = 0; step < 50; step++) {
        FlavorConfig.reset();
        expect(FlavorConfig.isInitialized, isFalse);
        expect(() => FlavorConfig.instance, throwsA(isA<StateError>()));

        // Random initialize
        if (step % 2 == 0) {
          FlavorConfig.initialize(flavor: AppFlavor.uat, env: const EnvUat());
          expect(FlavorConfig.isUat, isTrue);
        } else {
          FlavorConfig.initialize(flavor: AppFlavor.prod, env: const EnvProd());
          expect(FlavorConfig.isProd, isTrue);
        }

        FlavorConfig.reset();
        expect(FlavorConfig.isInitialized, isFalse);
      }
    });
  });
}
