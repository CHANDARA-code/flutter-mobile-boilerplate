import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modular_pattern/core/modular_core.dart';
import 'package:modular_pattern/modules/auth/auth_module.dart';
import 'package:modular_pattern/modules/posts/posts_module.dart';

void main() {
  late ModularContainer container;
  late ModularRouter router;
  late PostService postService;
  late AuthService authService;

  setUp(() {
    container = ModularContainer();
    router = ModularRouter();

    postService = PostService();
    authService = AuthService();

    container.registerSingleton<PostService>(postService);
    container.registerSingleton<AuthService>(authService);

    router.registerRoute('/posts/feed', (context, args) => const PostsFeedScreen());
    router.registerRoute('/profile', (context, args) => const Scaffold(body: Text('Profile Target Screen')));
    router.registerRoute('/auth/login', (context, args) => const Scaffold(body: Text('Login Target Screen')));
  });

  Widget buildTestWidget() {
    return MaterialApp(
      initialRoute: '/posts/feed',
      onGenerateRoute: router.onGenerateRoute,
    );
  }

  testWidgets('renders feed post items with authors and tags', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Posts Feed Module'), findsOneWidget);
    expect(find.text('Modular Architecture in Flutter'), findsOneWidget);
    expect(find.text('Feature-as-a-Module Isolation'), findsOneWidget);
    expect(find.text('By Martin Fowler'), findsOneWidget);
    expect(find.text('PostsModule'), findsWidgets);
  });

  testWidgets('filters posts via search query field', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Modular Architecture in Flutter'), findsOneWidget);
    expect(find.text('Feature-as-a-Module Isolation'), findsOneWidget);

    final searchField = find.byKey(const Key('post_search_field'));
    await tester.enterText(searchField, 'Isolation');
    await tester.pumpAndSettle();

    expect(find.text('Modular Architecture in Flutter'), findsNothing);
    expect(find.text('Feature-as-a-Module Isolation'), findsOneWidget);
  });

  testWidgets('toggles favorite status on button tap', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    final favBtn = find.byKey(const Key('favorite_button_mod_1'));
    expect(favBtn, findsOneWidget);

    final initialFav = postService.posts.first.isFavorite;
    await tester.tap(favBtn);
    await tester.pumpAndSettle();

    expect(postService.posts.first.isFavorite, equals(!initialFav));
  });

  testWidgets('creates post via modal dialog and renders it in feed', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('create_post_fab')));
    await tester.pumpAndSettle();

    expect(find.text('Create Post in Modular Feed'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('create_title_field')), 'Widget Test Modular Post');
    await tester.enterText(find.byKey(const Key('create_author_field')), 'Module Lead');
    await tester.enterText(find.byKey(const Key('create_body_field')), 'Created seamlessly inside widget test');

    await tester.tap(find.byKey(const Key('submit_create_post_button')));
    await tester.pumpAndSettle();

    expect(find.text('Create Post in Modular Feed'), findsNothing);
    expect(find.text('Widget Test Modular Post'), findsOneWidget);
    expect(find.text('By Module Lead'), findsOneWidget);
  });

  testWidgets('navigates to /profile on profile button tap', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_nav_button')));
    await tester.pumpAndSettle();

    expect(find.text('Profile Target Screen'), findsOneWidget);
  });

  testWidgets('logs out and navigates to /auth/login on logout button tap', (tester) async {
    authService.currentUserEmail = 'logged_in@flutter.dev';

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();

    expect(authService.isAuthenticated, isFalse);
    expect(find.text('Login Target Screen'), findsOneWidget);
  });
}
