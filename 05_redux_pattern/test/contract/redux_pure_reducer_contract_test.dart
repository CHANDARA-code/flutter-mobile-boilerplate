import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:redux_pattern/redux/actions.dart';
import 'package:redux_pattern/redux/app_state.dart';
import 'package:redux_pattern/redux/reducers.dart';

void main() {
  group('R3: Redux Pure Reducer Architectural Contract Tests', () {
    final samplePost = PostModel(
      id: 'contract_redux_1',
      title: 'Redux Purity Contract',
      body: 'Reducers must be pure synchronous functions with zero side effects',
      author: 'Redux Architect',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
    );

    test('Purity Contract: Reducer returns synchronous AppState and never returns Future', () {
      final state = AppState.initial();
      const action = FetchPostsAction();

      final result = appReducer(state, action);

      // Verify the return type is AppState and explicitly not Future
      expect(result, isA<AppState>());
      expect(result is Future, isFalse);
    });

    test('Side-Effect Free Contract: Input AppState and post collections are never mutated in-place', () {
      final initialPosts = List<PostModel>.unmodifiable([samplePost]);
      final state = AppState(
        isLoading: false,
        posts: initialPosts,
        searchQuery: '',
      );

      // Execute reducer with ToggleFavoriteAction
      final updatedState = appReducer(
        state,
        const ToggleFavoriteAction('contract_redux_1'),
      );

      // Verify original input state was not mutated in place
      expect(state.posts.first.isFavorite, isFalse);
      expect(updatedState.posts.first.isFavorite, isTrue);
      expect(identical(state, updatedState), isFalse);

      // Execute reducer with CreatePostSuccessAction
      final newPost = PostModel(
        id: 'new_contract_post',
        title: 'New',
        body: 'New',
        author: 'New',
        createdAt: DateTime(2026, 1, 2),
      );
      final afterCreate = appReducer(state, CreatePostSuccessAction(newPost));

      expect(state.posts.length, equals(1));
      expect(afterCreate.posts.length, equals(2));
    });

    test('Determinism Contract: Given identical (S, A), appReducer(S, A) strictly equals appReducer(S, A)', () {
      final state = AppState(
        isLoading: false,
        posts: [samplePost],
        searchQuery: '',
      );
      const action = SearchPostsAction('Purity');

      final run1 = appReducer(state, action);
      final run2 = appReducer(state, action);

      expect(run1, equals(run2));
      expect(run1.hashCode, equals(run2.hashCode));
      expect(run1.searchQuery, equals(run2.searchQuery));
    });

    test('Unknown Action Contract: Unrecognized action returns identical or equal state', () {
      final state = AppState(
        isLoading: false,
        posts: [samplePost],
        searchQuery: 'testing',
      );

      final result = appReducer(state, 'NON_EXISTENT_ACTION_STRING');
      expect(result, equals(state));
    });
  });
}
