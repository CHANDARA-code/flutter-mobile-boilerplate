import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modular_pattern/app_module.dart';
import 'package:modular_pattern/core/modular_core.dart';
import 'package:modular_pattern/main.dart';
import 'package:modular_pattern/modules/auth/auth_module.dart';

void main() {
  testWidgets('Full Modular Dynamic Cross-Module Navigation Flow', (tester) async {
    // 1. Initialize DI Container, Dynamic Router & AppModule
    final container = ModularContainer();
    final router = ModularRouter();

    final appModule = AppModule();
    appModule.initialize(container, router);

    // 2. Launch ModularApp
    await tester.pumpWidget(ModularApp(router: router));
    await tester.pumpAndSettle();

    // Verify initial route is /auth/login
    expect(find.text('Auth Module (Login)'), findsOneWidget);
    expect(find.text('Sign In to Feed Module'), findsOneWidget);

    // 3. User Login
    final emailField = find.widgetWithText(TextField, 'Email');
    final passField = find.widgetWithText(TextField, 'Password');

    await tester.enterText(emailField, 'lead@modular.flutter');
    await tester.enterText(passField, 'pass123');

    await tester.tap(find.text('Sign In to Feed Module'));
    await tester.pump(); // trigger loading
    await tester.pumpAndSettle(); // settle async delay and transition

    // 4. Verify landing on /posts/feed
    expect(find.text('Posts Feed Module'), findsOneWidget);
    expect(find.text('Modular Architecture in Flutter'), findsOneWidget);

    // 5. Search query filtering
    final searchField = find.byKey(const Key('post_search_field'));
    await tester.enterText(searchField, 'Route Table');
    await tester.pumpAndSettle();

    expect(find.text('Dynamic Route Table Registry'), findsOneWidget);
    expect(find.text('Modular Architecture in Flutter'), findsNothing);

    // Clear search
    await tester.enterText(searchField, '');
    await tester.pumpAndSettle();
    expect(find.text('Modular Architecture in Flutter'), findsOneWidget);

    // 6. Toggle Favorite
    final favBtn = find.byKey(const Key('favorite_button_mod_1'));
    await tester.tap(favBtn);
    await tester.pumpAndSettle();

    // 7. Create New Post via Modal
    await tester.tap(find.byKey(const Key('create_post_fab')));
    await tester.pumpAndSettle();

    expect(find.text('Create Post in Modular Feed'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('create_title_field')), 'Modular Integration Flow Post');
    await tester.enterText(find.byKey(const Key('create_author_field')), 'Full Flow Lead');
    await tester.enterText(find.byKey(const Key('create_body_field')), 'Verified dynamic route execution across modules');

    await tester.tap(find.byKey(const Key('submit_create_post_button')));
    await tester.pumpAndSettle();

    expect(find.text('Create Post in Modular Feed'), findsNothing);
    expect(find.text('Modular Integration Flow Post'), findsOneWidget);

    // 8. Dynamic Navigation to /profile
    await tester.tap(find.byKey(const Key('profile_nav_button')));
    await tester.pumpAndSettle();

    expect(find.text('Profile Module'), findsOneWidget);
    expect(find.text('lead@modular.flutter'), findsOneWidget);
    expect(find.text('Enterprise Modular Squad Lead'), findsOneWidget);

    // 9. Navigate back to Posts Feed
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Posts Feed Module'), findsOneWidget);

    // 10. Logout and redirect to /auth/login
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();

    expect(find.text('Auth Module (Login)'), findsOneWidget);
    final authService = container.get<AuthService>();
    expect(authService.isAuthenticated, isFalse);
  });
}
