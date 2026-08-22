import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mvc_pattern/controllers/post_controller.dart';
import 'package:mvc_pattern/models/post_model.dart';
import 'package:mvc_pattern/views/post_detail_view.dart';

void main() {
  group('PostDetailView Widget Tests (R2)', () {
    late PostController controller;
    late PostModel testPost;

    setUp(() {
      controller = PostController();
      testPost = PostModel(
        id: 'detail_test_1',
        title: 'Detail View Architecture',
        body: 'Detailed explanations of architectural patterns in mobile apps.',
        author: 'Sarah Connor',
        isFavorite: false,
        createdAt: DateTime(2026, 2, 20, 14, 30),
        dataSourceOrigin: 'Secure Storage',
      );
    });

    tearDown(() {
      controller.dispose();
    });

    Widget createTestableWidget() {
      return MaterialApp(
        home: PostDetailView(
          post: testPost,
          controller: controller,
        ),
      );
    }

    testWidgets('renders all post details correctly', (tester) async {
      await controller.fetchPosts(customPosts: [testPost]);

      await tester.pumpWidget(createTestableWidget());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('detail_title')), findsOneWidget);
      expect(find.text('Detail View Architecture'), findsOneWidget);
      expect(find.byKey(const Key('detail_author')), findsOneWidget);
      expect(find.text('By Sarah Connor'), findsOneWidget);
      expect(find.byKey(const Key('detail_body')), findsOneWidget);
      expect(find.text('Detailed explanations of architectural patterns in mobile apps.'), findsOneWidget);
      expect(find.text('Secure Storage'), findsOneWidget);
    });

    testWidgets('toggles favorite on post detail view', (tester) async {
      await controller.fetchPosts(customPosts: [testPost]);

      await tester.pumpWidget(createTestableWidget());
      await tester.pumpAndSettle();

      final favButton = find.byKey(const Key('detail_favorite_button'));
      expect(favButton, findsOneWidget);

      await tester.tap(favButton);
      await tester.pumpAndSettle();

      expect(controller.posts.first.isFavorite, isTrue);
    });

    testWidgets('shows confirmation dialog on delete and confirms deletion', (tester) async {
      await controller.fetchPosts(customPosts: [testPost]);

      await tester.pumpWidget(createTestableWidget());
      await tester.pumpAndSettle();

      final deleteButton = find.byKey(const Key('detail_delete_button'));
      expect(deleteButton, findsOneWidget);

      await tester.tap(deleteButton);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('delete_confirm_dialog')), findsOneWidget);
      expect(find.text('Delete Post'), findsOneWidget);

      // Confirm delete
      await tester.tap(find.byKey(const Key('dialog_confirm_delete_button')));
      await tester.pumpAndSettle();

      expect(controller.posts, isEmpty);
    });
  });
}
