import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clean_architecture/main.dart';
import 'package:clean_architecture/features/posts/data/datasources/post_local_data_source.dart';
import 'package:clean_architecture/features/posts/data/datasources/post_remote_data_source.dart';
import 'package:clean_architecture/features/posts/data/repositories/post_repository_impl.dart';
import 'package:clean_architecture/features/posts/domain/usecases/create_post.dart';
import 'package:clean_architecture/features/posts/domain/usecases/get_posts.dart';
import 'package:clean_architecture/features/posts/presentation/controllers/post_controller.dart';

void main() {
  testWidgets('Full Clean Architecture E2E User Flow', (tester) async {
    // 1. Initialize real Clean Architecture composition root
    final remoteDataSource = PostRemoteDataSourceImpl();
    final localDataSource = PostLocalDataSourceImpl();
    final repository = PostRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
    );

    final getPostsUseCase = GetPostsUseCase(repository);
    final createPostUseCase = CreatePostUseCase(repository);

    final controller = CleanPostController(
      getPostsUseCase: getPostsUseCase,
      createPostUseCase: createPostUseCase,
      postRepository: repository,
    );

    // 2. Launch CleanArchApp
    await tester.pumpWidget(CleanArchApp(controller: controller));
    await tester.pumpAndSettle();

    // Verify initial posts loaded from remote datasource
    expect(find.text('Clean Architecture Principles'), findsOneWidget);
    expect(find.text('Domain Layer Purity'), findsOneWidget);
    expect(find.text('UseCases as Business Rules'), findsOneWidget);

    // 3. Search query filtering
    final searchField = find.byKey(const Key('post_search_field'));
    await tester.enterText(searchField, 'Business');
    await tester.pumpAndSettle();

    expect(find.text('UseCases as Business Rules'), findsOneWidget);
    expect(find.text('Clean Architecture Principles'), findsNothing);

    // Clear search
    await tester.enterText(searchField, '');
    await tester.pumpAndSettle();
    expect(find.text('Clean Architecture Principles'), findsOneWidget);
    expect(find.text('Domain Layer Purity'), findsOneWidget);

    // 4. Toggle Favorite
    final favoriteButton = find.byKey(const Key('favorite_button_clean_101'));
    expect(favoriteButton, findsOneWidget);
    await tester.tap(favoriteButton);
    await tester.pumpAndSettle();

    // 5. Create new post via UI modal dialog
    final fab = find.byKey(const Key('create_post_fab'));
    await tester.tap(fab);
    await tester.pumpAndSettle();

    expect(find.text('Create New Post'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('create_title_field')), 'Integration Test Post');
    await tester.enterText(find.byKey(const Key('create_author_field')), 'E2E Runner');
    await tester.enterText(find.byKey(const Key('create_body_field')), 'Verified complete Clean Arch flow');

    await tester.tap(find.byKey(const Key('submit_create_post_button')));
    await tester.pumpAndSettle();

    // Verify dialog dismissed and new post rendered at top
    expect(find.text('Create New Post'), findsNothing);
    expect(find.text('Integration Test Post'), findsOneWidget);
    expect(find.text('By E2E Runner'), findsOneWidget);
    expect(find.text('Verified complete Clean Arch flow'), findsOneWidget);

    // 6. Force Refresh
    final refreshBtn = find.byKey(const Key('refresh_posts_button'));
    await tester.tap(refreshBtn);
    await tester.pumpAndSettle();

    expect(find.text('Clean Architecture Principles'), findsOneWidget);
  });
}
