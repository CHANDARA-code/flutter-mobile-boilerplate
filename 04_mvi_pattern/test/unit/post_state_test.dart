import 'package:flutter_test/flutter_test.dart';
import 'package:mvi_pattern/mvi/post_state.dart';

void main() {
  group('PostModel Tests', () {
    final date = DateTime(2026, 1, 1, 12, 0);
    final post = PostModel(
      id: '1',
      title: 'Title 1',
      body: 'Body 1',
      author: 'Author 1',
      isFavorite: false,
      createdAt: date,
      dataSourceOrigin: 'Local Memory',
    );

    test('PostModel properties and copyWith', () {
      expect(post.id, equals('1'));
      expect(post.title, equals('Title 1'));
      expect(post.body, equals('Body 1'));
      expect(post.author, equals('Author 1'));
      expect(post.isFavorite, isFalse);
      expect(post.createdAt, equals(date));
      expect(post.dataSourceOrigin, equals('Local Memory'));

      final updated = post.copyWith(isFavorite: true, title: 'Updated Title');
      expect(updated.isFavorite, isTrue);
      expect(updated.title, equals('Updated Title'));
      expect(updated.id, equals('1'));
      expect(updated.body, equals('Body 1'));
      expect(updated.author, equals('Author 1'));
    });

    test('PostModel fromJson and toJson serialization', () {
      final json = post.toJson();
      expect(json['id'], equals('1'));
      expect(json['title'], equals('Title 1'));
      expect(json['body'], equals('Body 1'));
      expect(json['author'], equals('Author 1'));
      expect(json['isFavorite'], isFalse);
      expect(json['createdAt'], equals(date.toIso8601String()));
      expect(json['dataSourceOrigin'], equals('Local Memory'));

      final fromJsonPost = PostModel.fromJson(json);
      expect(fromJsonPost, equals(post));
    });

    test('PostModel equality, hashCode and toString', () {
      final samePost = PostModel(
        id: '1',
        title: 'Title 1',
        body: 'Body 1',
        author: 'Author 1',
        isFavorite: false,
        createdAt: date,
        dataSourceOrigin: 'Local Memory',
      );
      final diffPost = post.copyWith(id: '2');

      expect(post, equals(samePost));
      expect(post.hashCode, equals(samePost.hashCode));
      expect(post, isNot(equals(diffPost)));
      expect(post.toString(), contains('PostModel(id: 1, title: Title 1'));
    });
  });

  group('PostState Tests', () {
    final post1 = PostModel(
      id: '1',
      title: 'Flutter Architecture',
      body: 'State management and patterns',
      author: 'John Doe',
      createdAt: DateTime(2026, 1, 1),
    );
    final post2 = PostModel(
      id: '2',
      title: 'Redux deep dive',
      body: 'Pure functions and store',
      author: 'Jane Smith',
      createdAt: DateTime(2026, 1, 2),
    );

    test('PostState.initial() default state values', () {
      const state = PostState.initial();
      expect(state.status, equals(PostStatus.initial));
      expect(state.posts, isEmpty);
      expect(state.searchQuery, isEmpty);
      expect(state.errorMessage, isNull);
      expect(state.isCreating, isFalse);
      expect(state.filteredPosts, isEmpty);
    });

    test('PostState copyWith updates fields correctly and allows clearing error', () {
      const state = PostState.initial();
      final loadingState = state.copyWith(status: PostStatus.loading);
      expect(loadingState.status, equals(PostStatus.loading));

      final successState = loadingState.copyWith(
        status: PostStatus.success,
        posts: [post1, post2],
      );
      expect(successState.status, equals(PostStatus.success));
      expect(successState.posts.length, equals(2));

      final errorState = successState.copyWith(
        status: PostStatus.failure,
        errorMessage: 'Network error',
      );
      expect(errorState.errorMessage, equals('Network error'));

      final clearedErrorState = errorState.copyWith(clearError: true);
      expect(clearedErrorState.errorMessage, isNull);
    });

    test('PostState.filteredPosts filtering behavior', () {
      final state = PostState(
        status: PostStatus.success,
        posts: [post1, post2],
        searchQuery: '',
      );

      // Empty query returns all posts
      expect(state.filteredPosts.length, equals(2));

      // Match title case-insensitively
      final stateMatchTitle = state.copyWith(searchQuery: 'flutter');
      expect(stateMatchTitle.filteredPosts.length, equals(1));
      expect(stateMatchTitle.filteredPosts.first.id, equals('1'));

      // Match body case-insensitively
      final stateMatchBody = state.copyWith(searchQuery: 'pure');
      expect(stateMatchBody.filteredPosts.length, equals(1));
      expect(stateMatchBody.filteredPosts.first.id, equals('2'));

      // Match author case-insensitively
      final stateMatchAuthor = state.copyWith(searchQuery: 'john');
      expect(stateMatchAuthor.filteredPosts.length, equals(1));
      expect(stateMatchAuthor.filteredPosts.first.id, equals('1'));

      // No match
      final stateNoMatch = state.copyWith(searchQuery: 'nonexistent');
      expect(stateNoMatch.filteredPosts, isEmpty);
    });

    test('PostState equality, hashCode, and toString', () {
      final state1 = PostState(
        status: PostStatus.success,
        posts: [post1],
        searchQuery: 'flutter',
        errorMessage: null,
        isCreating: false,
      );
      final state2 = PostState(
        status: PostStatus.success,
        posts: [post1],
        searchQuery: 'flutter',
        errorMessage: null,
        isCreating: false,
      );
      final state3 = state1.copyWith(searchQuery: 'dart');

      expect(state1, equals(state2));
      expect(state1.hashCode, equals(state2.hashCode));
      expect(state1, isNot(equals(state3)));
      expect(state1.toString(), contains('PostState(status: PostStatus.success'));
    });
  });
}
