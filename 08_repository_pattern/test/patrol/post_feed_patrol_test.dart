import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/app.dart';
import 'package:repository_pattern/datasources/post_local_datasource.dart';
import 'package:repository_pattern/datasources/post_memory_cache.dart';
import 'package:repository_pattern/datasources/post_remote_datasource.dart';
import 'package:repository_pattern/repositories/post_repository_impl.dart';

void main() {
  group('Patrol-Style E2E User Flow Tests', () {
    testWidgets('Completes full feed navigation and theme toggling workflow', (tester) async {
      final repo = PostRepositoryImpl(
        remoteDataSource: PostRemoteDataSource(),
        localDataSource: PostLocalDataSource(),
        memoryCache: PostMemoryCache(ttl: const Duration(seconds: 30)),
      );

      await tester.pumpWidget(RepositoryApp(repository: repo));
      await tester.pumpAndSettle();

      // 1. Verify Feed loaded
      expect(find.text('Organization Boilerplate'), findsOneWidget);

      // 2. Toggle Theme
      final themeBtn = find.byTooltip('Toggle Light/Dark Theme');
      expect(themeBtn, findsOneWidget);
      await tester.tap(themeBtn);
      await tester.pumpAndSettle();

      // 3. Search Posts
      final searchInput = find.byType(TextField);
      await tester.enterText(searchInput, 'Architecture');
      await tester.pumpAndSettle();

      // 4. Reset Search
      await tester.enterText(searchInput, '');
      await tester.pumpAndSettle();

      // 5. Toggle Online/Offline
      final onlineSwitch = find.byType(Switch);
      await tester.tap(onlineSwitch);
      await tester.pumpAndSettle();

      expect(repo.isOnline, isFalse);
    });
  });
}
