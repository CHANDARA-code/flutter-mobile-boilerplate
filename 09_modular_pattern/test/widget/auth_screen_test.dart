import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modular_pattern/core/modular_core.dart';
import 'package:modular_pattern/modules/auth/auth_module.dart';

void main() {
  late ModularContainer container;
  late ModularRouter router;
  late AuthService authService;

  setUp(() {
    container = ModularContainer();
    router = ModularRouter();
    authService = AuthService();
    container.registerSingleton<AuthService>(authService);

    router.registerRoute('/auth/login', (context, args) => const LoginScreen());
    router.registerRoute('/posts/feed', (context, args) => const Scaffold(body: Text('Posts Feed Target Screen')));
  });

  Widget buildTestWidget() {
    return MaterialApp(
      initialRoute: '/auth/login',
      onGenerateRoute: router.onGenerateRoute,
    );
  }

  testWidgets('renders login screen elements', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Auth Module (Login)'), findsOneWidget);
    expect(find.text('Feature-as-a-Module Demo'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);
    expect(find.text('Sign In to Feed Module'), findsOneWidget);
  });

  testWidgets('tapping sign in button authenticates and routes to /posts/feed', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    final emailField = find.widgetWithText(TextField, 'Email');
    final passField = find.widgetWithText(TextField, 'Password');

    await tester.enterText(emailField, 'testuser@flutter.dev');
    await tester.enterText(passField, 'mypassword');

    await tester.tap(find.text('Sign In to Feed Module'));
    await tester.pump(); // Start async login
    await tester.pumpAndSettle(); // Settle navigation

    expect(authService.isAuthenticated, isTrue);
    expect(authService.currentUserEmail, equals('testuser@flutter.dev'));
    expect(find.text('Posts Feed Target Screen'), findsOneWidget);
  });
}
