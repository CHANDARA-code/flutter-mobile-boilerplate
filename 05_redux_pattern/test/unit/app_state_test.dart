import 'package:flutter_test/flutter_test.dart';
import 'package:redux_pattern/redux/app_state.dart';

void main() {
  group('AppState and PostModel Unit Tests', () {
    final date = DateTime(2026, 1, 1, 12, 0);
    final post1 = PostModel(
      id: '1',
      title: 'Redux Architecture Overview',
      body: 'Single store with unidirectional flow',
      author: 'Dan',
      isFavorite: false,
      createdAt: date,
      dataSourceOrigin: 'Local Memory',
    );
    final post2 = PostModel(
      id: '2',
      title: 'State Immutability Practices',
      body: 'Never mutate current state in reducers',
      author: 'Sophie',
      isFavorite: true,
      createdAt: date.add(const Duration(days: 1)),
      dataSourceOrigin: 'Local Memory',
    );

    test('PostModel properties, copyWith, serialization, equality', () {
      expect(post1.id, equals('1'));
      expect(post1.title, equals('Redux Architecture Overview'));
      expect(post1.body, equals('Single store with unidirectional flow'));
      expect(post1.author, equals('Dan'));
      expect(post1.isFavorite, isFalse);

      final updated = post1.copyWith(isFavorite: true, title: 'New Title');
      expect(updated.isFavorite, isTrue);
      expect(updated.title, equals('New Title'));

      final json = post1.toJson();
      final fromJson = PostModel.fromJson(json);
      expect(fromJson, equals(post1));
      expect(fromJson.hashCode, equals(post1.hashCode));
      expect(post1.toString(), contains('PostModel(id: 1'));
    });

    test('AppState.initial() returns correct unpopulated defaults', () {
      final state = AppState.initial();
      expect(state.isLoading, isFalse);
      expect(state.posts, isEmpty);
      expect(state.searchQuery, isEmpty);
      expect(state.errorMessage, isNull);
      expect(state.isCreating, isFalse);
      expect(state.filteredPosts, isEmpty);
    });

    test('AppState copyWith updates fields and preserves unchanged values', () {
      final initial = AppState.initial();
      final loadingState = initial.copyWith(isLoading: true);
      expect(loadingState.isLoading, isTrue);
      expect(loadingState.posts, isEmpty);

      final loadedState = loadingState.copyWith(
        isLoading: false,
        posts: [post1, post2],
      );
      expect(loadedState.isLoading, isFalse);
      expect(loadedState.posts.length, equals(2));

      final errorState = loadedState.copyWith(
        errorMessage: 'Something went wrong',
      );
      expect(errorState.errorMessage, equals('Something went wrong'));

      final clearedState = errorState.copyWith(clearError: true);
      expect(clearedState.errorMessage, isNull);
    });

    test('AppState.filteredPosts filters posts based on searchQuery', () {
      final state = AppState(
        isLoading: false,
        posts: [post1, post2],
        searchQuery: '',
      );

      // Empty query returns all posts
      expect(state.filteredPosts.length, equals(2));

      // Match title
      final titleFilter = state.copyWith(searchQuery: 'redux');
      expect(titleFilter.filteredPosts.length, equals(1));
      expect(titleFilter.filteredPosts.first.id, equals('1'));

      // Match body
      final bodyFilter = state.copyWith(searchQuery: 'mutate');
      expect(bodyFilter.filteredPosts.length, equals(1));
      expect(bodyFilter.filteredPosts.first.id, equals('2'));

      // Match author
      final authorFilter = state.copyWith(searchQuery: 'sophie');
      expect(authorFilter.filteredPosts.length, equals(1));
      expect(authorFilter.filteredPosts.first.id, equals('2'));

      // No match
      final noMatch = state.copyWith(searchQuery: 'flutter_bloc');
      expect(noMatch.filteredPosts, isEmpty);
    });

    test('AppState equality, hashCode and toString', () {
      final state1 = AppState(
        isLoading: false,
        posts: [post1],
        searchQuery: 'test',
        errorMessage: null,
        isCreating: false,
      );
      final state2 = AppState(
        isLoading: false,
        posts: [post1],
        searchQuery: 'test',
        errorMessage: null,
        isCreating: false,
      );
      final state3 = state1.copyWith(isLoading: true);

      expect(state1, equals(state2));
      expect(state1.hashCode, equals(state2.hashCode));
      expect(state1, isNot(equals(state3)));
      expect(state1.toString(), contains('AppState(isLoading: false'));
    });
  });
}
