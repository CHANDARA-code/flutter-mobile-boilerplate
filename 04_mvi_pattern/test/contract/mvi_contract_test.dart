import 'package:flutter_test/flutter_test.dart';
import 'package:mvi_pattern/mvi/post_intent.dart';
import 'package:mvi_pattern/mvi/post_state.dart';
import 'package:mvi_pattern/mvi/post_store.dart';

void main() {
  group('R3: MVI Architecture Contract & Isolation Tests', () {
    final samplePost = PostModel(
      id: 'contract_1',
      title: 'Contract Testing Post',
      body: 'Testing MVI boundaries and immutability',
      author: 'Contract Auditor',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
    );

    test('Immutability Contract: copyWith must return a new distinct instance without mutating original', () {
      final originalState = PostState(
        status: PostStatus.success,
        posts: [samplePost],
        searchQuery: '',
      );

      final nextState = originalState.copyWith(
        searchQuery: 'new query',
        posts: [samplePost.copyWith(isFavorite: true)],
      );

      // Verify original instance remains unaltered
      expect(originalState.searchQuery, isEmpty);
      expect(originalState.posts.first.isFavorite, isFalse);

      // Verify next instance has new values
      expect(nextState.searchQuery, equals('new query'));
      expect(nextState.posts.first.isFavorite, isTrue);
      expect(identical(originalState, nextState), isFalse);
    });

    test('Unidirectional Data Flow Contract: Store state is mutated strictly via processIntent', () async {
      final store = PostStore(initialState: const PostState.initial());
      expect(store.value.status, equals(PostStatus.initial));

      // Attempting to mutate post state through intent execution
      await store.processIntent(const SearchPostsIntent('Contract Search'));
      expect(store.value.searchQuery, equals('Contract Search'));

      await store.processIntent(const LoadPostsIntent());
      expect(store.value.status, equals(PostStatus.success));

      store.dispose();
    });

    test('Deterministic Reducer Contract: Reducer output depends strictly on (State, Intent, Inputs)', () {
      const stateA = PostState.initial();
      final post = samplePost;

      final result1 = PostStore.reduce(
        stateA,
        const LoadPostsIntent(),
        loadedPosts: [post],
      );
      final result2 = PostStore.reduce(
        stateA,
        const LoadPostsIntent(),
        loadedPosts: [post],
      );

      expect(result1, equals(result2));
      expect(result1.hashCode, equals(result2.hashCode));
      expect(result1.posts, equals(result2.posts));
    });

    test('PostState and PostModel value equality and hash code contracts', () {
      final state1 = PostState(
        status: PostStatus.success,
        posts: [samplePost],
        searchQuery: 'query',
        errorMessage: null,
      );
      final state2 = PostState(
        status: PostStatus.success,
        posts: [samplePost],
        searchQuery: 'query',
        errorMessage: null,
      );

      expect(state1, equals(state2));
      expect(state1.hashCode, equals(state2.hashCode));

      final mutatedModel = samplePost.copyWith(isFavorite: true);
      expect(samplePost, isNot(equals(mutatedModel)));
    });
  });
}
