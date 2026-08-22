import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repository_pattern/models/post_model.dart';
import 'package:repository_pattern/repositories/post_repository.dart';
import 'package:repository_pattern/views/repository_demo_screen.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late MockPostRepository mockRepository;

  final samplePosts = [
    PostModel(
      id: '1',
      title: 'Repository Caching Demo',
      body: 'Demonstrating 3-tier caching with L1, L2, L3',
      author: 'Martin Fowler',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: '🌐 Remote Cloud API (L3)',
    ),
    PostModel(
      id: '2',
      title: 'Offline-First Storage',
      body: 'Persisting data in local SQLite database',
      author: 'Eric Evans',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 2),
      dataSourceOrigin: '💾 Local Disk DB (L2)',
    ),
  ];

  setUp(() {
    mockRepository = MockPostRepository();
    when(() => mockRepository.isOnline).thenReturn(true);
  });

  Widget buildTestWidget() {
    return MaterialApp(
      home: RepositoryDemoScreen(repository: mockRepository),
    );
  }

  testWidgets('renders post cards with titles, authors, and origin chips', (tester) async {
    when(() => mockRepository.getPosts(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => samplePosts);

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Repository Pattern Demo'), findsOneWidget);
    expect(find.text('Repository Caching Demo'), findsOneWidget);
    expect(find.text('Offline-First Storage'), findsOneWidget);
    expect(find.text('By Martin Fowler'), findsOneWidget);
    expect(find.text('By Eric Evans'), findsOneWidget);
    expect(find.text('🌐 Remote Cloud API (L3)'), findsOneWidget);
    expect(find.text('💾 Local Disk DB (L2)'), findsOneWidget);
  });

  testWidgets('toggles network switch and updates repository.isOnline', (tester) async {
    when(() => mockRepository.getPosts(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => samplePosts);

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Network: ONLINE'), findsOneWidget);

    final switchFinder = find.byType(Switch);
    expect(switchFinder, findsOneWidget);

    await tester.tap(switchFinder);
    await tester.pumpAndSettle();

    verify(() => mockRepository.isOnline = false).called(1);
    expect(find.text('Network: OFFLINE SIMULATED'), findsOneWidget);
  });

  testWidgets('tapping Clear RAM Cache invokes repository.clearMemoryCache and shows SnackBar', (tester) async {
    when(() => mockRepository.getPosts(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => samplePosts);
    when(() => mockRepository.clearMemoryCache()).thenReturn(null);

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    final clearCacheBtn = find.byIcon(Icons.cleaning_services);
    expect(clearCacheBtn, findsOneWidget);

    await tester.tap(clearCacheBtn);
    await tester.pumpAndSettle();

    verify(() => mockRepository.clearMemoryCache()).called(1);
    expect(find.text('L1 RAM Cache Cleared! Next fetch will read from Disk or API.'), findsOneWidget);
  });

  testWidgets('tapping Force Network Refresh calls getPosts with forceRefresh = true', (tester) async {
    when(() => mockRepository.getPosts(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => samplePosts);

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    final refreshBtn = find.byIcon(Icons.refresh);
    expect(refreshBtn, findsOneWidget);

    await tester.tap(refreshBtn);
    await tester.pumpAndSettle();

    verify(() => mockRepository.getPosts(forceRefresh: true)).called(1);
  });

  testWidgets('displays error state and retries on button tap', (tester) async {
    when(() => mockRepository.getPosts(forceRefresh: any(named: 'forceRefresh')))
        .thenThrow(Exception('Offline: No cached data available on local storage.'));

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Offline: No cached data available on local storage.'), findsOneWidget);
    expect(find.text('Try Fetching Again'), findsOneWidget);

    // Setup success on retry
    when(() => mockRepository.getPosts(forceRefresh: true))
        .thenAnswer((_) async => samplePosts);

    await tester.tap(find.text('Try Fetching Again'));
    await tester.pumpAndSettle();

    expect(find.text('Repository Caching Demo'), findsOneWidget);
  });

  testWidgets('opens new post dialog, saves through repository, and refreshes feed', (tester) async {
    when(() => mockRepository.getPosts(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => samplePosts);

    final createdPost = PostModel(
      id: '3',
      title: 'Created In Dialog',
      body: 'Post created through widget test dialog',
      author: 'Dialog Author',
      createdAt: DateTime(2026, 1, 3),
      dataSourceOrigin: '🌐 Remote Cloud API (L3)',
    );

    when(() => mockRepository.createPost('Created In Dialog', 'Post created through widget test dialog', 'Dialog Author'))
        .thenAnswer((_) async => createdPost);

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Tap FAB
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('New Post (Repository)'), findsOneWidget);

    // Enter form details
    final titleField = find.widgetWithText(TextField, 'Title');
    final authorField = find.widgetWithText(TextField, 'Author');
    final contentField = find.widgetWithText(TextField, 'Content');

    await tester.enterText(titleField, 'Created In Dialog');
    await tester.enterText(authorField, 'Dialog Author');
    await tester.enterText(contentField, 'Post created through widget test dialog');

    await tester.tap(find.text('Save through Repository'));
    await tester.pumpAndSettle();

    verify(() => mockRepository.createPost('Created In Dialog', 'Post created through widget test dialog', 'Dialog Author')).called(1);
    expect(find.text('New Post (Repository)'), findsNothing);
  });
}
