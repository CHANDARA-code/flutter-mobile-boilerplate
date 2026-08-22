import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/models/post_model.dart';
import 'package:repository_pattern/presentation/view_models/post_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/presentation/views/post_feed_screen.dart';
import 'package:repository_pattern/repositories/post_repository.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  late MockPostRepository mockRepository;

  final samplePosts = [
    PostModel(
      id: '1',
      title: 'Architecting Flutter',
      body: 'Clean code and repository patterns.',
      author: 'Tech Lead',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
      dataSourceOrigin: '🌐 Cloud API',
    ),
  ];

  setUp(() {
    mockRepository = MockPostRepository();
    when(() => mockRepository.isOnline).thenReturn(true);
    when(() => mockRepository.getPosts(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => samplePosts);
  });

  Widget createTestWidget() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeViewModel>(create: (_) => ThemeViewModel()),
        ChangeNotifierProvider<PostViewModel>(
          create: (_) => PostViewModel(repository: mockRepository),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: const PostFeedScreen(),
      ),
    );
  }

  group('PostFeedScreen Widget Tests', () {
    testWidgets('renders feed screen and displays loaded posts', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Organization Boilerplate'), findsOneWidget);
      expect(find.text('Architecting Flutter'), findsOneWidget);
      expect(find.text('Clean code and repository patterns.'), findsOneWidget);
      expect(find.text('Tech Lead'), findsOneWidget);
    });

    testWidgets('filters posts when search text is entered', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final searchField = find.byType(TextField);
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'NonMatchingQuery');
      await tester.pumpAndSettle();

      expect(find.text('Architecting Flutter'), findsNothing);
      expect(find.text('No posts found.'), findsOneWidget);
    });

    testWidgets('shows offline banner when offline mode is toggled', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Online Mode (Cloud L3 Active)'), findsOneWidget);

      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);

      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(find.text('Offline Mode (Local L2 Disk Fallback)'), findsOneWidget);
    });
  });
}
