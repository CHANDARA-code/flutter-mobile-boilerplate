import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/app.dart';
import 'package:repository_pattern/datasources/post_local_datasource.dart';
import 'package:repository_pattern/datasources/post_memory_cache.dart';
import 'package:repository_pattern/datasources/post_remote_datasource.dart';
import 'package:repository_pattern/repositories/post_repository_impl.dart';

void main() {
  group('Post Feed Flow Tests', () {
    testWidgets('Patrol/UI Flow: Navigate, fetch posts, and verify multi-tier status', (tester) async {
      final memoryCache = PostMemoryCache(ttl: const Duration(seconds: 30));
      final localDiskDb = PostLocalDataSource();
      final remoteCloudApi = PostRemoteDataSource();

      final repository = PostRepositoryImpl(
        remoteDataSource: remoteCloudApi,
        localDataSource: localDiskDb,
        memoryCache: memoryCache,
      );

      await tester.pumpWidget(RepositoryApp(repository: repository));
      await tester.pumpAndSettle();

      // Verify app bar title
      expect(find.text('Organization Boilerplate'), findsOneWidget);

      // Verify Online mode is active initially
      expect(find.text('Online Mode (Cloud L3 Active)'), findsOneWidget);

      // Verify refresh action exists
      expect(find.byIcon(Icons.refresh), findsOneWidget);

      // Tap refresh
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();

      // Verify state remains consistent
      expect(find.text('Organization Boilerplate'), findsOneWidget);
    });
  });
}

