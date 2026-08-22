import 'package:flutter_test/flutter_test.dart';
import 'package:redux_pattern/redux/actions.dart';
import 'package:redux_pattern/redux/app_state.dart';

void main() {
  group('Redux Actions Tests', () {
    final samplePost = PostModel(
      id: '1',
      title: 'Action Post',
      body: 'Testing actions',
      author: 'Tester',
      createdAt: DateTime(2026, 1, 1),
    );

    test('FetchPostsAction instantiation, equality and toString', () {
      const a1 = FetchPostsAction();
      const a2 = FetchPostsAction(forceRefresh: false);
      const a3 = FetchPostsAction(forceRefresh: true);

      expect(a1, equals(a2));
      expect(a1.hashCode, equals(a2.hashCode));
      expect(a1, isNot(equals(a3)));
      expect(a1.toString(), contains('FetchPostsAction(forceRefresh: false)'));
    });

    test('FetchPostsSuccessAction instantiation, equality and toString', () {
      final a1 = FetchPostsSuccessAction([samplePost]);
      final a2 = FetchPostsSuccessAction([samplePost]);
      final a3 = FetchPostsSuccessAction([]);

      expect(a1, equals(a2));
      expect(a1.hashCode, equals(a2.hashCode));
      expect(a1, isNot(equals(a3)));
      expect(a1.posts.length, equals(1));
      expect(a1.toString(), contains('FetchPostsSuccessAction(postsCount: 1)'));
    });

    test('FetchPostsFailureAction instantiation, equality and toString', () {
      const a1 = FetchPostsFailureAction('404 Not Found');
      const a2 = FetchPostsFailureAction('404 Not Found');
      const a3 = FetchPostsFailureAction('500 Error');

      expect(a1, equals(a2));
      expect(a1.hashCode, equals(a2.hashCode));
      expect(a1, isNot(equals(a3)));
      expect(a1.error, equals('404 Not Found'));
      expect(a1.toString(), contains('FetchPostsFailureAction(error: "404 Not Found")'));
    });

    test('SearchPostsAction instantiation, equality and toString', () {
      const a1 = SearchPostsAction('Redux');
      const a2 = SearchPostsAction('Redux');
      const a3 = SearchPostsAction('Bloc');

      expect(a1, equals(a2));
      expect(a1.hashCode, equals(a2.hashCode));
      expect(a1, isNot(equals(a3)));
      expect(a1.query, equals('Redux'));
      expect(a1.toString(), contains('SearchPostsAction(query: "Redux")'));
    });

    test('ToggleFavoriteAction instantiation, equality and toString', () {
      const a1 = ToggleFavoriteAction('post_1');
      const a2 = ToggleFavoriteAction('post_1');
      const a3 = ToggleFavoriteAction('post_2');

      expect(a1, equals(a2));
      expect(a1.hashCode, equals(a2.hashCode));
      expect(a1, isNot(equals(a3)));
      expect(a1.postId, equals('post_1'));
      expect(a1.toString(), contains('ToggleFavoriteAction(postId: "post_1")'));
    });

    test('CreatePostAction instantiation, equality and toString', () {
      const a1 = CreatePostAction(
        title: 'Title',
        body: 'Body',
        author: 'Author',
      );
      const a2 = CreatePostAction(
        title: 'Title',
        body: 'Body',
        author: 'Author',
      );
      const a3 = CreatePostAction(
        title: 'Other Title',
        body: 'Body',
        author: 'Author',
      );

      expect(a1, equals(a2));
      expect(a1.hashCode, equals(a2.hashCode));
      expect(a1, isNot(equals(a3)));
      expect(a1.title, equals('Title'));
      expect(a1.body, equals('Body'));
      expect(a1.author, equals('Author'));
      expect(a1.toString(), contains('CreatePostAction(title: "Title"'));
    });

    test('CreatePostSuccessAction instantiation, equality and toString', () {
      final a1 = CreatePostSuccessAction(samplePost);
      final a2 = CreatePostSuccessAction(samplePost);
      final a3 = CreatePostSuccessAction(samplePost.copyWith(id: '2'));

      expect(a1, equals(a2));
      expect(a1.hashCode, equals(a2.hashCode));
      expect(a1, isNot(equals(a3)));
      expect(a1.post.id, equals('1'));
      expect(a1.toString(), contains('CreatePostSuccessAction(post: 1)'));
    });

    test('CreatePostFailureAction instantiation, equality and toString', () {
      const a1 = CreatePostFailureAction('Create Error');
      const a2 = CreatePostFailureAction('Create Error');
      const a3 = CreatePostFailureAction('Timeout');

      expect(a1, equals(a2));
      expect(a1.hashCode, equals(a2.hashCode));
      expect(a1, isNot(equals(a3)));
      expect(a1.error, equals('Create Error'));
      expect(a1.toString(), contains('CreatePostFailureAction(error: "Create Error")'));
    });

    test('ClearErrorAction instantiation, equality and toString', () {
      const a1 = ClearErrorAction();
      const a2 = ClearErrorAction();

      expect(a1, equals(a2));
      expect(a1.hashCode, equals(a2.hashCode));
      expect(a1.toString(), equals('ClearErrorAction()'));
    });
  });
}
