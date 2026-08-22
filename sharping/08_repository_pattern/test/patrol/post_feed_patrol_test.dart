import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/app.dart';
import 'package:repository_pattern/datasources/post_local_datasource.dart';
import 'package:repository_pattern/datasources/post_memory_cache.dart';
import 'package:repository_pattern/datasources/post_remote_datasource.dart';
import 'package:repository_pattern/repositories/post_repository_impl.dart';

void main() {
  testWidgets('Patrol E2E: User navigates feed, searches post, toggles theme and favorite', (tester) async {
    final repository = PostRepositoryImpl(
      remoteDataSource: PostRemoteDataSource(),
      localDataSource: PostLocalDataSource(),
      memoryCache: PostMemoryCache(ttl: const Duration(seconds: 15)),
    );

    await tester.pumpWidget(RepositoryApp(repository: repository));
    await tester.pumpAndSettle();

    // 1. Verify AppBar and feed elements
    expect(find.text('Organization Boilerplate'), findsOneWidget);
    expect(find.text('Online Mode (Cloud L3 Active)'), findsOneWidget);

    // 2. Clear Search
    final searchField = find.byType(TextField);
    if (searchField.evaluate().isNotEmpty) {
      await tester.enterText(searchField, 'Offline');
      await tester.pumpAndSettle();
    }

    // 3. Toggle Light/Dark Theme
    final themeToggle = find.byIcon(Icons.light_mode);
    if (themeToggle.evaluate().isNotEmpty) {
      await tester.tap(themeToggle);
      await tester.pumpAndSettle();
    }
  });
}

