import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viper_pattern/entity/post_entity.dart';
import 'package:viper_pattern/presenter/post_presenter.dart';
import 'package:viper_pattern/view/post_view.dart';

class StubPresenterForWidgetTest implements PostPresenterContract {
  PostViewContract? view;
  bool viewDidLoadCalled = false;
  bool onRefreshCalled = false;
  String? searchParam;
  String? favoriteParam;
  String? createdTitle;
  String? createdBody;
  String? createdAuthor;
  PostEntity? tappedPost;
  bool onRetryCalled = false;

  @override
  void viewDidLoad() {
    viewDidLoadCalled = true;
  }

  @override
  void onRefreshRequested() {
    onRefreshCalled = true;
  }

  @override
  void onSearchQueryChanged(String query) {
    searchParam = query;
  }

  @override
  void onFavoriteToggled(String postId) {
    favoriteParam = postId;
  }

  @override
  void onCreatePostRequested({
    required String title,
    required String body,
    required String author,
  }) {
    createdTitle = title;
    createdBody = body;
    createdAuthor = author;
  }

  @override
  void onPostTapped(BuildContext context, PostEntity post) {
    tappedPost = post;
  }

  @override
  void onRetryTapped() {
    onRetryCalled = true;
  }
}

void main() {
  final samplePosts = [
    PostEntity(
      id: '1',
      title: 'Widget VIPER Post 1',
      body: 'Testing UI elements in VIPER view',
      author: 'Widget Tester',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
    ),
    PostEntity(
      id: '2',
      title: 'Widget VIPER Post 2',
      body: 'Second card for widget validation',
      author: 'QA Architect',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 2),
    ),
  ];

  Widget buildTestApp(PostPresenterContract presenter) {
    return MaterialApp(
      home: PostScreen(presenter: presenter),
    );
  }

  group('PostView Widget Tests', () {
    testWidgets('R2: Calls viewDidLoad on presenter when initialized', (tester) async {
      final presenter = StubPresenterForWidgetTest();
      await tester.pumpWidget(buildTestApp(presenter));

      expect(presenter.viewDidLoadCalled, isTrue);
    });

    testWidgets('R2: Renders loading indicator when showLoading() is called', (tester) async {
      final presenter = StubPresenterForWidgetTest();
      await tester.pumpWidget(buildTestApp(presenter));

      final state = tester.state<PostScreenState>(find.byType(PostScreen));
      state.showLoading();
      await tester.pump();

      expect(find.byKey(const Key('loading_indicator')), findsOneWidget);
    });

    testWidgets('R2: Renders error banner and handles retry button tap', (tester) async {
      final presenter = StubPresenterForWidgetTest();
      await tester.pumpWidget(buildTestApp(presenter));

      final state = tester.state<PostScreenState>(find.byType(PostScreen));
      state.showError('VIPER Data Fetch Failed');
      await tester.pump();

      expect(find.byKey(const Key('error_banner')), findsOneWidget);
      expect(find.text('VIPER Data Fetch Failed'), findsOneWidget);
      expect(find.byKey(const Key('retry_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('retry_button')));
      await tester.pump();

      expect(presenter.onRetryCalled, isTrue);
    });

    testWidgets('R2: Renders post cards with title, body, author, and favorite icons', (tester) async {
      final presenter = StubPresenterForWidgetTest();
      await tester.pumpWidget(buildTestApp(presenter));

      final state = tester.state<PostScreenState>(find.byType(PostScreen));
      state.showPosts(samplePosts);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('post_card_1')), findsOneWidget);
      expect(find.text('Widget VIPER Post 1'), findsOneWidget);
      expect(find.text('Testing UI elements in VIPER view'), findsOneWidget);
      expect(find.text('By Widget Tester'), findsOneWidget);

      expect(find.byKey(const Key('post_card_2')), findsOneWidget);
      expect(find.text('Widget VIPER Post 2'), findsOneWidget);
      expect(find.text('By QA Architect'), findsOneWidget);

      final icon1 = tester.widget<Icon>(find.byKey(const Key('favorite_icon_1')));
      expect(icon1.icon, equals(Icons.favorite_border));

      final icon2 = tester.widget<Icon>(find.byKey(const Key('favorite_icon_2')));
      expect(icon2.icon, equals(Icons.favorite));
    });

    testWidgets('R2: Search bar input triggers presenter.onSearchQueryChanged', (tester) async {
      final presenter = StubPresenterForWidgetTest();
      await tester.pumpWidget(buildTestApp(presenter));

      await tester.enterText(find.byKey(const Key('search_text_field')), 'SearchQuery');
      await tester.pumpAndSettle();

      expect(presenter.searchParam, equals('SearchQuery'));
    });

    testWidgets('R2: Tapping favorite button triggers presenter.onFavoriteToggled', (tester) async {
      final presenter = StubPresenterForWidgetTest();
      await tester.pumpWidget(buildTestApp(presenter));

      final state = tester.state<PostScreenState>(find.byType(PostScreen));
      state.showPosts(samplePosts);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('favorite_button_1')));
      await tester.pumpAndSettle();

      expect(presenter.favoriteParam, equals('1'));
    });

    testWidgets('R2: Tapping post card triggers presenter.onPostTapped', (tester) async {
      final presenter = StubPresenterForWidgetTest();
      await tester.pumpWidget(buildTestApp(presenter));

      final state = tester.state<PostScreenState>(find.byType(PostScreen));
      state.showPosts(samplePosts);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('post_card_1')));
      await tester.pumpAndSettle();

      expect(presenter.tappedPost, equals(samplePosts.first));
    });

    testWidgets('R2: FAB opens create post dialog and submits via presenter', (tester) async {
      final presenter = StubPresenterForWidgetTest();
      await tester.pumpWidget(buildTestApp(presenter));

      await tester.tap(find.byKey(const Key('create_post_fab')));
      await tester.pumpAndSettle();

      expect(find.text('Create New Post'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('create_post_title_field')), 'Created VIPER Title');
      await tester.enterText(find.byKey(const Key('create_post_body_field')), 'Created VIPER Body');
      await tester.enterText(find.byKey(const Key('create_post_author_field')), 'VIPER Dev');

      await tester.tap(find.byKey(const Key('submit_create_button')));
      await tester.pumpAndSettle();

      expect(presenter.createdTitle, equals('Created VIPER Title'));
      expect(presenter.createdBody, equals('Created VIPER Body'));
      expect(presenter.createdAuthor, equals('VIPER Dev'));
      expect(find.text('Create New Post'), findsNothing);
    });
  });
}
