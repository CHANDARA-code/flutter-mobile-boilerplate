import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modular_pattern/app_module.dart';
import 'package:modular_pattern/core/modular_core.dart';

void main() {
  group('Modular Architecture Decoupling & Isolation Contract', () {
    test('AuthModule must not import from PostsModule or ProfileModule', () {
      final authDir = Directory('lib/modules/auth');
      final authFiles = authDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));

      for (final file in authFiles) {
        final content = file.readAsStringSync();
        expect(content.contains('posts_module.dart'), isFalse,
            reason: 'AuthModule file ${file.path} must NOT import posts_module.dart');
        expect(content.contains('profile_module.dart'), isFalse,
            reason: 'AuthModule file ${file.path} must NOT import profile_module.dart');
      }
    });

    test('ProfileModule must not import from PostsModule', () {
      final profileDir = Directory('lib/modules/profile');
      final profileFiles = profileDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));

      for (final file in profileFiles) {
        final content = file.readAsStringSync();
        expect(content.contains('posts_module.dart'), isFalse,
            reason: 'ProfileModule file ${file.path} must NOT import posts_module.dart');
      }
    });

    test('PostsModule must not import from ProfileModule', () {
      final postsDir = Directory('lib/modules/posts');
      final postsFiles = postsDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));

      for (final file in postsFiles) {
        final content = file.readAsStringSync();
        expect(content.contains('profile_module.dart'), isFalse,
            reason: 'PostsModule file ${file.path} must NOT import profile_module.dart');
      }
    });

    test('Dynamic route registry contracts resolve all required application routes', () {
      final container = ModularContainer();
      final router = ModularRouter();
      final appModule = AppModule();
      appModule.initialize(container, router);

      final expectedRoutes = ['/auth/login', '/posts/feed', '/profile'];

      for (final routeName in expectedRoutes) {
        final route = router.onGenerateRoute(RouteSettings(name: routeName));
        expect(route, isNotNull, reason: 'Route $routeName must generate a valid route');
        expect(route, isA<MaterialPageRoute>(), reason: 'Route $routeName must produce a MaterialPageRoute');
      }
    });
  });
}
