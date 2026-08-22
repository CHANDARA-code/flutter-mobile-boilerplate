import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:repository_pattern/app.dart';
import 'package:repository_pattern/datasources/post_local_datasource.dart';
import 'package:repository_pattern/datasources/post_memory_cache.dart';
import 'package:repository_pattern/datasources/post_remote_datasource.dart';
import 'package:repository_pattern/repositories/post_repository_impl.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('End-to-End User Flow: Load feed, toggle offline mode, and create post', (tester) async {
    final repository = PostRepositoryImpl(
      remoteDataSource: PostRemoteDataSource(),
      localDataSource: PostLocalDataSource(),
      memoryCache: PostMemoryCache(ttl: const Duration(seconds: 10)),
    );

    await tester.pumpWidget(RepositoryApp(repository: repository));
    await tester.pumpAndSettle();

    // 1. Verify Feed Loaded
    expect(find.text('Organization Boilerplate'), findsOneWidget);
    expect(find.text('Multi-Tier Caching in Repository Pattern'), findsOneWidget);

    // 2. Toggle to Offline Mode
    final switchFinder = find.byType(Switch);
    expect(switchFinder, findsOneWidget);
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();

    expect(find.text('Offline Mode (Local L2 Disk Fallback)'), findsOneWidget);

    // 3. Open Create Post Dialog
    final fabFinder = find.byType(FloatingActionButton);
    expect(fabFinder, findsOneWidget);
    await tester.tap(fabFinder);
    await tester.pumpAndSettle();

    expect(find.text('Create New Post'), findsOneWidget);

    // 4. Enter Post Details
    final textFields = find.byType(TextField);
    await tester.enterText(textFields.at(0), 'Offline Created Post');
    await tester.enterText(textFields.at(1), 'Integration Tester');
    await tester.enterText(textFields.at(2), 'This post was saved offline to L2 Disk.');

    // 5. Submit Dialog
    final publishButton = find.text('Publish');
    await tester.tap(publishButton);
    await tester.pumpAndSettle();

    // 6. Verify New Post is Displayed in Feed
    expect(find.text('Offline Created Post'), findsOneWidget);
  });
}
