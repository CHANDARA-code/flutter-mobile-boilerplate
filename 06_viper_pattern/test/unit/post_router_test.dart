import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viper_pattern/entity/post_entity.dart';
import 'package:viper_pattern/interactor/post_interactor.dart';
import 'package:viper_pattern/presenter/post_presenter.dart';
import 'package:viper_pattern/router/post_router.dart';
import 'package:viper_pattern/view/post_view.dart';

class MockPresenterForRouter implements PostPresenterContract {
  bool onCreateCalled = false;

  @override
  void viewDidLoad() {}

  @override
  void onRefreshRequested() {}

  @override
  void onSearchQueryChanged(String query) {}

  @override
  void onFavoriteToggled(String postId) {}

  @override
  void onCreatePostRequested({
    required String title,
    required String body,
    required String author,
  }) {
    onCreateCalled = true;
  }

  @override
  void onPostTapped(BuildContext context, PostEntity post) {}

  @override
  void onRetryTapped() {}
}

void main() {
  group('PostRouter Unit & Navigation Tests', () {
    test('createPostModule correctly constructs and wires VIPER components', () {
      final widget = PostRouter.createPostModule();

      expect(widget, isA<PostScreen>());
      final postScreen = widget as PostScreen;
      expect(postScreen.presenter, isA<PostPresenter>());

      final presenter = postScreen.presenter as PostPresenter;
      expect(presenter.interactor, isA<PostInteractor>());
      expect(presenter.router, isA<PostRouter>());

      final interactor = presenter.interactor as PostInteractor;
      expect(interactor.presenter, equals(presenter));
    });

    testWidgets('navigateToPostDetail pushes detail screen on navigator stack', (tester) async {
      final router = PostRouter();
      final post = PostEntity(
        id: 'detail_1',
        title: 'Detail Post Title',
        body: 'Detailed VIPER post explanation',
        author: 'VIPER Guru',
        createdAt: DateTime(2026, 1, 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: ElevatedButton(
                  key: const Key('nav_button'),
                  onPressed: () => router.navigateToPostDetail(context, post),
                  child: const Text('Go to Detail'),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('nav_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('detail_app_title')), findsOneWidget);
      expect(find.text('Detail Post Title'), findsWidgets);
      expect(find.text('Author: VIPER Guru'), findsOneWidget);
      expect(find.text('Detailed VIPER post explanation'), findsOneWidget);
    });

    testWidgets('showCreatePostModal displays creation dialog and submits via presenter', (tester) async {
      final router = PostRouter();
      final presenter = MockPresenterForRouter();

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: ElevatedButton(
                  key: const Key('modal_button'),
                  onPressed: () => router.showCreatePostModal(context, presenter),
                  child: const Text('Open Modal'),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('modal_button')));
      await tester.pumpAndSettle();

      expect(find.text('Create New Post'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('create_post_title_field')), 'Router Test Title');
      await tester.enterText(find.byKey(const Key('create_post_body_field')), 'Router Test Body');
      await tester.enterText(find.byKey(const Key('create_post_author_field')), 'Router Author');

      await tester.tap(find.byKey(const Key('submit_create_button')));
      await tester.pumpAndSettle();

      expect(presenter.onCreateCalled, isTrue);
      expect(find.text('Create New Post'), findsNothing);
    });
  });
}
