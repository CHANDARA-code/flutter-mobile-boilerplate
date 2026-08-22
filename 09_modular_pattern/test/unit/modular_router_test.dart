import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modular_pattern/core/modular_core.dart';

void main() {
  group('ModularRouter (Dynamic Route Table)', () {
    late ModularRouter router;

    setUp(() {
      router = ModularRouter();
    });

    test('registerRoute stores builder and onGenerateRoute returns MaterialPageRoute for registered path', () {
      router.registerRoute('/test/path', (context, args) => const Text('Test Screen'));

      final route = router.onGenerateRoute(const RouteSettings(name: '/test/path'));

      expect(route, isNotNull);
      expect(route, isA<MaterialPageRoute>());
      expect(route?.settings.name, equals('/test/path'));
    });

    test('onGenerateRoute forwards arguments properly to route builder', () {
      dynamic capturedArgs;
      router.registerRoute('/test/args', (context, args) {
        capturedArgs = args;
        return const SizedBox();
      });

      final route = router.onGenerateRoute(
        const RouteSettings(name: '/test/args', arguments: {'userId': 1234}),
      );

      expect(route, isNotNull);
      expect(route, isA<MaterialPageRoute>());
      // Trigger builder
      (route as MaterialPageRoute).builder(FakeBuildContext());
      expect(capturedArgs, equals({'userId': 1234}));
    });

    test('onGenerateRoute returns null for unregistered routes', () {
      final route = router.onGenerateRoute(const RouteSettings(name: '/unregistered/route'));
      expect(route, isNull);
    });
  });
}

class FakeBuildContext extends Fake implements BuildContext {}
