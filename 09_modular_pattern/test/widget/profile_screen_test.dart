import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modular_pattern/core/modular_core.dart';
import 'package:modular_pattern/modules/auth/auth_module.dart';
import 'package:modular_pattern/modules/profile/profile_module.dart';

void main() {
  late ModularContainer container;
  late ModularRouter router;
  late AuthService authService;

  setUp(() {
    container = ModularContainer();
    router = ModularRouter();
    authService = AuthService();
    container.registerSingleton<AuthService>(authService);

    router.registerRoute('/profile', (context, args) => const ProfileScreen());
  });

  Widget buildTestWidget() {
    return MaterialApp(
      initialRoute: '/profile',
      onGenerateRoute: router.onGenerateRoute,
    );
  }

  testWidgets('renders profile screen for authenticated user', (tester) async {
    authService.currentUserEmail = 'architect@flutter.dev';

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Profile Module'), findsOneWidget);
    expect(find.text('architect@flutter.dev'), findsOneWidget);
    expect(find.text('Enterprise Modular Squad Lead'), findsOneWidget);
    expect(find.text('Module Isolation Status'), findsOneWidget);
    expect(find.text('AuthModule, PostsModule, ProfileModule'), findsOneWidget);
  });

  testWidgets('renders Guest User when unauthenticated', (tester) async {
    authService.currentUserEmail = null;

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Guest User'), findsOneWidget);
  });
}
