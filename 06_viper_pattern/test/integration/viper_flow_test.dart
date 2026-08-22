import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viper_pattern/entity/post_entity.dart';
import 'package:viper_pattern/interactor/post_interactor.dart';
import 'package:viper_pattern/main.dart';

class FlowIntegrationViperDataSource implements PostDataSource {
  final List<PostEntity> _posts = [
    PostEntity(
      id: 'viper_flow_1',
      title: 'VIPER Integration Flow Post 1',
      body: 'Full stack verification of VIPER pattern',
      author: 'VIPER Engineer',
      isFavorite: false,
      createdAt: DateTime(2026, 1, 1),
    ),
    PostEntity(
      id: 'viper_flow_2',
      title: 'VIPER Integration Flow Post 2',
      body: 'Testing search and favorite interaction in VIPER',
      author: 'QA Lead',
      isFavorite: true,
      createdAt: DateTime(2026, 1, 2),
    ),
  ];

  bool simulateError = false;

  @override
  Future<List<PostEntity>> fetchPosts({bool forceRefresh = false}) async {
    await Future<void>.delayed(Duration.zero);
    if (simulateError) {
      throw Exception('VIPER Simulated Network Outage');
    }
    return List<PostEntity>.from(_posts);
  }

  @override
  Future<PostEntity> createPost({
    required String title,
    required String body,
    required String author,
  }) async {
    await Future<void>.delayed(Duration.zero);
    if (simulateError) {
      throw Exception('VIPER Create Failed');
    }
    final created = PostEntity(
      id: 'viper_flow_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      body: body,
      author: author,
      isFavorite: false,
      createdAt: DateTime.now(),
      dataSourceOrigin: 'Local Memory',
    );
    _posts.insert(0, created);
    return created;
  }
}

void main() {
  group('R4: VIPER Full User Flow Integration Tests', () {
    testWidgets('Full VIPER Flow: Boot -> Fetch -> Search -> Favorite -> Create -> Detail Navigation -> Error Recovery', (tester) async {
      final dataSource = FlowIntegrationViperDataSource();

      // 1. App Startup
      await tester.pumpWidget(ViperApp(dataSource: dataSource));
      await tester.pumpAndSettle();

      // Verify posts rendered from initial fetch
      expect(find.byKey(const Key('post_card_viper_flow_1')), findsOneWidget);
      expect(find.byKey(const Key('post_card_viper_flow_2')), findsOneWidget);
      expect(find.text('VIPER Integration Flow Post 1'), findsOneWidget);
      expect(find.text('VIPER Integration Flow Post 2'), findsOneWidget);

      // 2. Search query filter
      await tester.enterText(find.byKey(const Key('search_text_field')), 'Post 1');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('post_card_viper_flow_1')), findsOneWidget);
      expect(find.byKey(const Key('post_card_viper_flow_2')), findsNothing);

      // Clear search
      await tester.tap(find.byKey(const Key('clear_search_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('post_card_viper_flow_1')), findsOneWidget);
      expect(find.byKey(const Key('post_card_viper_flow_2')), findsOneWidget);

      // 3. Favorite toggle
      final favIconBefore = tester.widget<Icon>(find.byKey(const Key('favorite_icon_viper_flow_1')));
      expect(favIconBefore.icon, equals(Icons.favorite_border));

      await tester.tap(find.byKey(const Key('favorite_button_viper_flow_1')));
      await tester.pumpAndSettle();

      final favIconAfter = tester.widget<Icon>(find.byKey(const Key('favorite_icon_viper_flow_1')));
      expect(favIconAfter.icon, equals(Icons.favorite));

      // 4. Create Post Dialog Flow
      await tester.tap(find.byKey(const Key('create_post_fab')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('create_post_title_field')), 'Brand New VIPER Post');
      await tester.enterText(find.byKey(const Key('create_post_body_field')), 'VIPER modules communicate seamlessly');
      await tester.enterText(find.byKey(const Key('create_post_author_field')), 'VIPER Master');

      await tester.tap(find.byKey(const Key('submit_create_button')));
      await tester.pumpAndSettle();

      expect(find.text('Brand New VIPER Post'), findsOneWidget);
      expect(find.text('By VIPER Master'), findsOneWidget);

      // 5. Navigate to Detail Screen via Router
      await tester.tap(find.text('Brand New VIPER Post'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('detail_app_title')), findsOneWidget);
      expect(find.text('Author: VIPER Master'), findsOneWidget);
      expect(find.text('VIPER modules communicate seamlessly'), findsOneWidget);

      // Pop back to list
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('app_title')), findsOneWidget);

      // 6. Error and Retry Flow
      dataSource.simulateError = true;
      // Refresh
      await tester.fling(find.byKey(const Key('post_list_view')), const Offset(0, 300), 1000);
      await tester.pumpAndSettle();

      // Error banner is displayed
      expect(find.byKey(const Key('error_banner')), findsOneWidget);
      expect(find.text('VIPER Simulated Network Outage'), findsOneWidget);

      // Recover via retry button
      dataSource.simulateError = false;
      await tester.tap(find.byKey(const Key('retry_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('error_banner')), findsNothing);
      expect(find.text('Brand New VIPER Post'), findsOneWidget);
    });
  });
}
