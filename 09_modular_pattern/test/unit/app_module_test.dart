import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modular_pattern/app_module.dart';
import 'package:modular_pattern/core/modular_core.dart';
import 'package:modular_pattern/modules/auth/auth_module.dart';
import 'package:modular_pattern/modules/posts/posts_module.dart';

void main() {
  group('AppModule (Module Aggregator)', () {
    test('initialize registers all feature dependencies and routes', () {
      final container = ModularContainer();
      final router = ModularRouter();
      final appModule = AppModule();

      expect(appModule.modules.length, equals(3));

      appModule.initialize(container, router);

      // Verify DI registrations
      expect(container.isRegistered<AuthService>(), isTrue);
      expect(container.isRegistered<PostService>(), isTrue);

      // Verify Route registrations
      final loginRoute = router.onGenerateRoute(const RouteSettings(name: '/auth/login'));
      final feedRoute = router.onGenerateRoute(const RouteSettings(name: '/posts/feed'));
      final profileRoute = router.onGenerateRoute(const RouteSettings(name: '/profile'));

      expect(loginRoute, isNotNull);
      expect(feedRoute, isNotNull);
      expect(profileRoute, isNotNull);
    });
  });
}
