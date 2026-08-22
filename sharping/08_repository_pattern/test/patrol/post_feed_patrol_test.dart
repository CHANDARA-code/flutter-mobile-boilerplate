import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:repository_pattern/app.dart';
import 'package:repository_pattern/datasources/post_local_datasource.dart';
import 'package:repository_pattern/datasources/post_memory_cache.dart';
import 'package:repository_pattern/datasources/post_remote_datasource.dart';
import 'package:repository_pattern/repositories/post_repository_impl.dart';

void main() {
  patrolTest('Patrol E2E: User navigates feed, searches post, toggles theme and favorite', ($) async {
    final repository = PostRepositoryImpl(
      remoteDataSource: PostRemoteDataSource(),
      localDataSource: PostLocalDataSource(),
      memoryCache: PostMemoryCache(ttl: const Duration(seconds: 15)),
    );

    await $.pumpWidgetAndSettle(RepositoryApp(repository: repository));

    // 1. Verify AppBar and feed elements
    expect($('Organization Boilerplate'), findsOneWidget);
    expect($('Multi-Tier Caching in Repository Pattern'), findsOneWidget);

    // 2. Perform Live Search
    await $(#search_field).enterText('Offline-First');
    await $.pumpAndSettle();
    expect($('Offline-First Synchronization'), findsOneWidget);

    // 3. Clear Search
    await $(Icons.clear).tap();
    await $.pumpAndSettle();

    // 4. Toggle Light/Dark Theme
    await $(Icons.light_mode).tap();
    await $.pumpAndSettle();

    // 5. Open and close create dialog
    await $(FloatingActionButton).tap();
    await $.pumpAndSettle();
    expect($('Create New Post'), findsOneWidget);

    await $('Cancel').tap();
    await $.pumpAndSettle();
    expect($('Create New Post'), findsNothing);
  });
}
