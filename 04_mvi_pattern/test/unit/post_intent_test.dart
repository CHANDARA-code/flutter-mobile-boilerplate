import 'package:flutter_test/flutter_test.dart';
import 'package:mvi_pattern/mvi/post_intent.dart';

void main() {
  group('PostIntent Tests', () {
    test('LoadPostsIntent instantiation, equality and toString', () {
      const intent1 = LoadPostsIntent();
      const intent2 = LoadPostsIntent(forceRefresh: false);
      const intent3 = LoadPostsIntent(forceRefresh: true);

      expect(intent1, equals(intent2));
      expect(intent1.hashCode, equals(intent2.hashCode));
      expect(intent1, isNot(equals(intent3)));
      expect(intent1.forceRefresh, isFalse);
      expect(intent3.forceRefresh, isTrue);
      expect(intent1.toString(), contains('LoadPostsIntent(forceRefresh: false)'));
    });

    test('SearchPostsIntent instantiation, equality and toString', () {
      const intent1 = SearchPostsIntent('flutter');
      const intent2 = SearchPostsIntent('flutter');
      const intent3 = SearchPostsIntent('dart');

      expect(intent1, equals(intent2));
      expect(intent1.hashCode, equals(intent2.hashCode));
      expect(intent1, isNot(equals(intent3)));
      expect(intent1.query, equals('flutter'));
      expect(intent1.toString(), contains('SearchPostsIntent(query: "flutter")'));
    });

    test('ToggleFavoriteIntent instantiation, equality and toString', () {
      const intent1 = ToggleFavoriteIntent('123');
      const intent2 = ToggleFavoriteIntent('123');
      const intent3 = ToggleFavoriteIntent('456');

      expect(intent1, equals(intent2));
      expect(intent1.hashCode, equals(intent2.hashCode));
      expect(intent1, isNot(equals(intent3)));
      expect(intent1.postId, equals('123'));
      expect(intent1.toString(), contains('ToggleFavoriteIntent(postId: "123")'));
    });

    test('CreatePostIntent instantiation, equality and toString', () {
      const intent1 = CreatePostIntent(
        title: 'New Title',
        body: 'New Body',
        author: 'New Author',
      );
      const intent2 = CreatePostIntent(
        title: 'New Title',
        body: 'New Body',
        author: 'New Author',
      );
      const intent3 = CreatePostIntent(
        title: 'Different Title',
        body: 'New Body',
        author: 'New Author',
      );

      expect(intent1, equals(intent2));
      expect(intent1.hashCode, equals(intent2.hashCode));
      expect(intent1, isNot(equals(intent3)));
      expect(intent1.title, equals('New Title'));
      expect(intent1.body, equals('New Body'));
      expect(intent1.author, equals('New Author'));
      expect(intent1.toString(), contains('CreatePostIntent(title: "New Title"'));
    });

    test('RetryIntent instantiation, equality and toString', () {
      const intent1 = RetryIntent();
      const intent2 = RetryIntent();

      expect(intent1, equals(intent2));
      expect(intent1.hashCode, equals(intent2.hashCode));
      expect(intent1.toString(), equals('RetryIntent()'));
    });
  });
}
