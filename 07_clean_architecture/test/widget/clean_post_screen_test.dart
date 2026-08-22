import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:clean_architecture/features/posts/domain/entities/post.dart';
import 'package:clean_architecture/features/posts/domain/repositories/post_repository.dart';
import 'package:clean_architecture/features/posts/domain/usecases/create_post.dart';
import 'package:clean_architecture/features/posts/domain/usecases/get_posts.dart';
import 'package:clean_architecture/features/posts/presentation/controllers/post_controller.dart';
import 'package:clean_architecture/features/posts/presentation/views/post_screen.dart';
import 'package:clean_architecture/core/error/failures.dart';

class MockGetPostsUseCase extends Mock implements GetPostsUseCase {}
class MockCreatePostUseCase extends Mock implements CreatePostUseCase {}
class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late MockGetPostsUseCase mockGetPostsUseCase;
  late MockCreatePostUseCase mockCreatePostUseCase;
  late MockPostRepository mockPostRepository;
  late CleanPostController controller;

  final samplePosts = [
    Post(
      id: '1',
      title: 'Clean Architecture Principles',
      body: 'Separation of concerns is maintained with independent layers.',
      author: 'Robert C. Martin',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: '🌐 Remote API',
    ),
    Post(
      id: '2',
      title: 'Domain Purity in Practice',
      body: 'Pure Dart domain entities and use cases.',
      author: 'Uncle Bob',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 2),
      dataSourceOrigin: '💾 Local Cache',
    ),
  ];

  setUp(() {
    mockGetPostsUseCase = MockGetPostsUseCase();
    mockCreatePostUseCase = MockCreatePostUseCase();
    mockPostRepository = MockPostRepository();

    controller = CleanPostController(
      getPostsUseCase: mockGetPostsUseCase,
      createPostUseCase: mockCreatePostUseCase,
      postRepository: mockPostRepository,
    );
  });

  Widget buildTestWidget() {
    return MaterialApp(
      home: CleanPostScreen(controller: controller),
    );
  }

  testWidgets('renders list of post cards with titles, authors, and origins', (tester) async {
    when(() => mockGetPostsUseCase(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => samplePosts);

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Clean Architecture Principles'), findsOneWidget);
    expect(find.text('Domain Purity in Practice'), findsOneWidget);
    expect(find.text('By Robert C. Martin'), findsOneWidget);
    expect(find.text('By Uncle Bob'), findsOneWidget);
    expect(find.text('🌐 Remote API'), findsOneWidget);
    expect(find.text('💾 Local Cache'), findsOneWidget);
  });

  testWidgets('filters posts via search query text field', (tester) async {
    when(() => mockGetPostsUseCase(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => samplePosts);

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Clean Architecture Principles'), findsOneWidget);
    expect(find.text('Domain Purity in Practice'), findsOneWidget);

    final searchField = find.byKey(const Key('post_search_field'));
    await tester.enterText(searchField, 'Purity');
    await tester.pumpAndSettle();

    expect(find.text('Clean Architecture Principles'), findsNothing);
    expect(find.text('Domain Purity in Practice'), findsOneWidget);
  });

  testWidgets('displays loading spinner when fetching initial posts', (tester) async {
    when(() => mockGetPostsUseCase(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async {
      await Future.delayed(const Duration(milliseconds: 200));
      return samplePosts;
    });

    await tester.pumpWidget(buildTestWidget());
    await tester.pump(); // Start frame

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle(); // Complete async
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Clean Architecture Principles'), findsOneWidget);
  });

  testWidgets('displays error view and retries on button tap', (tester) async {
    when(() => mockGetPostsUseCase(forceRefresh: any(named: 'forceRefresh')))
        .thenThrow(const ServerFailure('Failed to connect to backend'));

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('error_view')), findsOneWidget);
    expect(find.text('Failed to connect to backend'), findsOneWidget);
    expect(find.byKey(const Key('retry_button')), findsOneWidget);

    // Setup success for retry
    when(() => mockGetPostsUseCase(forceRefresh: true))
        .thenAnswer((_) async => samplePosts);

    await tester.tap(find.byKey(const Key('retry_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('error_view')), findsNothing);
    expect(find.text('Clean Architecture Principles'), findsOneWidget);
  });

  testWidgets('toggles favorite icon on card tap', (tester) async {
    when(() => mockGetPostsUseCase(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => List.from(samplePosts));
    when(() => mockPostRepository.toggleFavorite('1'))
        .thenAnswer((_) async => {});

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    final favButton = find.byKey(const Key('favorite_button_1'));
    expect(favButton, findsOneWidget);

    await tester.tap(favButton);
    await tester.pumpAndSettle();

    verify(() => mockPostRepository.toggleFavorite('1')).called(1);
  });

  testWidgets('opens create post dialog, submits, and updates list', (tester) async {
    when(() => mockGetPostsUseCase(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => List.from(samplePosts));

    final newPost = Post(
      id: '3',
      title: 'Created From Modal',
      body: 'Content submitted in widget test',
      author: 'Modal Tester',
      createdAt: DateTime(2026, 1, 3),
      dataSourceOrigin: '🌐 Remote API',
    );

    when(() => mockCreatePostUseCase('Created From Modal', 'Content submitted in widget test', 'Modal Tester'))
        .thenAnswer((_) async => newPost);

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Tap FAB
    final fab = find.byKey(const Key('create_post_fab'));
    await tester.tap(fab);
    await tester.pumpAndSettle();

    expect(find.text('Create New Post'), findsOneWidget);

    // Fill form
    await tester.enterText(find.byKey(const Key('create_title_field')), 'Created From Modal');
    await tester.enterText(find.byKey(const Key('create_author_field')), 'Modal Tester');
    await tester.enterText(find.byKey(const Key('create_body_field')), 'Content submitted in widget test');

    // Submit
    await tester.tap(find.byKey(const Key('submit_create_post_button')));
    await tester.pumpAndSettle();

    // Verify dialog dismissed and new post rendered
    expect(find.text('Create New Post'), findsNothing);
    expect(find.text('Created From Modal'), findsOneWidget);
    expect(find.text('By Modal Tester'), findsOneWidget);
  });
}
