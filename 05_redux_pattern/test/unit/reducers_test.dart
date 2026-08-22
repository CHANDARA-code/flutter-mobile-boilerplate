import 'package:flutter_test/flutter_test.dart';
import 'package:redux_pattern/redux/actions.dart';
import 'package:redux_pattern/redux/app_state.dart';
import 'package:redux_pattern/redux/reducers.dart';

void main() {
  group('Redux Reducers Unit Tests', () {
    final samplePost1 = PostModel(
      id: '1',
      title: 'First Post',
      body: 'Body 1',
      author: 'Author 1',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
    );
    final samplePost2 = PostModel(
      id: '2',
      title: 'Second Post',
      body: 'Body 2',
      author: 'Author 2',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 2),
    );

    test('FetchPostsAction sets isLoading to true and clears error', () {
      final state = AppState(
        isLoading: false,
        posts: [samplePost1],
        errorMessage: 'Previous error',
      );

      final nextState = appReducer(state, const FetchPostsAction());

      expect(nextState.isLoading, isTrue);
      expect(nextState.errorMessage, isNull);
      expect(nextState.posts, equals([samplePost1]));
    });

    test('FetchPostsSuccessAction sets isLoading to false and updates posts', () {
      final state = AppState(
        isLoading: true,
        posts: [],
        errorMessage: 'Old error',
      );

      final nextState = appReducer(
        state,
        FetchPostsSuccessAction([samplePost1, samplePost2]),
      );

      expect(nextState.isLoading, isFalse);
      expect(nextState.posts, equals([samplePost1, samplePost2]));
      expect(nextState.errorMessage, isNull);
    });

    test('FetchPostsFailureAction sets isLoading to false and populates errorMessage', () {
      final state = AppState(
        isLoading: true,
        posts: [samplePost1],
      );

      final nextState = appReducer(
        state,
        const FetchPostsFailureAction('Connection timeout'),
      );

      expect(nextState.isLoading, isFalse);
      expect(nextState.errorMessage, equals('Connection timeout'));
      expect(nextState.posts, equals([samplePost1]));
    });

    test('SearchPostsAction updates searchQuery in state', () {
      final state = AppState(
        isLoading: false,
        posts: [samplePost1, samplePost2],
        searchQuery: '',
      );

      final nextState = appReducer(
        state,
        const SearchPostsAction('Second'),
      );

      expect(nextState.searchQuery, equals('Second'));
      expect(nextState.filteredPosts.length, equals(1));
      expect(nextState.filteredPosts.first.id, equals('2'));
    });

    test('ToggleFavoriteAction toggles target post favorite status', () {
      final state = AppState(
        isLoading: false,
        posts: [samplePost1, samplePost2],
      );

      // Toggle post 1 (false -> true)
      final stateAfterToggle1 = appReducer(
        state,
        const ToggleFavoriteAction('1'),
      );
      expect(stateAfterToggle1.posts.firstWhere((p) => p.id == '1').isFavorite, isTrue);
      expect(stateAfterToggle1.posts.firstWhere((p) => p.id == '2').isFavorite, isTrue);

      // Toggle post 2 (true -> false)
      final stateAfterToggle2 = appReducer(
        stateAfterToggle1,
        const ToggleFavoriteAction('2'),
      );
      expect(stateAfterToggle2.posts.firstWhere((p) => p.id == '2').isFavorite, isFalse);
    });

    test('CreatePostAction sets isCreating to true', () {
      final state = AppState.initial();
      final nextState = appReducer(
        state,
        const CreatePostAction(
          title: 'New',
          body: 'Content',
          author: 'Me',
        ),
      );
      expect(nextState.isCreating, isTrue);
    });

    test('CreatePostSuccessAction prepends new post and resets isCreating', () {
      final state = AppState(
        isLoading: false,
        posts: [samplePost1],
        isCreating: true,
      );
      final newPost = PostModel(
        id: 'new_99',
        title: 'Fresh Post',
        body: 'Fresh Body',
        author: 'Fresh Author',
        createdAt: DateTime(2026, 1, 3),
      );

      final nextState = appReducer(
        state,
        CreatePostSuccessAction(newPost),
      );

      expect(nextState.isCreating, isFalse);
      expect(nextState.posts.length, equals(2));
      expect(nextState.posts.first, equals(newPost));
    });

    test('CreatePostFailureAction sets errorMessage and resets isCreating', () {
      final state = AppState(isCreating: true);

      final nextState = appReducer(
        state,
        const CreatePostFailureAction('Create failed'),
      );

      expect(nextState.isCreating, isFalse);
      expect(nextState.errorMessage, equals('Create failed'));
    });

    test('ClearErrorAction clears error message', () {
      final state = AppState(errorMessage: 'Some error');
      final nextState = appReducer(state, const ClearErrorAction());
      expect(nextState.errorMessage, isNull);
    });

    test('Unknown action returns unchanged state', () {
      final state = AppState(
        isLoading: false,
        posts: [samplePost1],
        searchQuery: 'test',
      );

      final nextState = appReducer(state, 'unknown_arbitrary_action');
      expect(identical(state, nextState) || state == nextState, isTrue);
    });
  });
}
