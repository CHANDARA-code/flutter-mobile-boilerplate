import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/datasources/post_local_datasource.dart';
import 'package:repository_pattern/datasources/post_memory_cache.dart';
import 'package:repository_pattern/datasources/post_remote_datasource.dart';
import 'package:repository_pattern/main.dart';
import 'package:repository_pattern/repositories/post_repository_impl.dart';

void main() {
  testWidgets('Full Multi-Tier Repository Online/Offline User Flow', (tester) async {
    // 1. Initialize real Multi-Tier dependencies
    final memoryCache = PostMemoryCache(ttl: const Duration(seconds: 20));
    final localDiskDb = PostLocalDataSource();
    final remoteCloudApi = PostRemoteDataSource();

    final repository = PostRepositoryImpl(
      remoteDataSource: remoteCloudApi,
      localDataSource: localDiskDb,
      memoryCache: memoryCache,
    );

    // 2. Launch RepositoryApp
    await tester.pumpWidget(RepositoryApp(repository: repository));
    await tester.pumpAndSettle();

    // Initial state: Online Cloud API fetch
    expect(find.text('Multi-Tier Caching in Repository Pattern'), findsOneWidget);
    expect(find.text('🌐 Remote Cloud API (L3)'), findsWidgets);
    expect(find.text('Network: ONLINE'), findsOneWidget);

    // 3. Clear L1 RAM Cache
    final clearBtn = find.byIcon(Icons.cleaning_services);
    await tester.tap(clearBtn);
    await tester.pumpAndSettle();
    expect(find.text('L1 RAM Cache Cleared! Next fetch will read from Disk or API.'), findsOneWidget);

    // 4. Toggle Network to OFFLINE
    final switchFinder = find.byType(Switch);
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();
    expect(find.text('Network: OFFLINE SIMULATED'), findsOneWidget);
    expect(repository.isOnline, isFalse);

    // 5. Invalidate RAM cache again while offline to force reading from Disk
    repository.clearMemoryCache();
    final refreshBtn = find.byIcon(Icons.refresh);
    await tester.tap(refreshBtn);
    await tester.pumpAndSettle();

    // Posts should now display Local Disk DB (L2) origin
    expect(find.text('💾 Local Disk DB (L2)'), findsWidgets);

    // 6. Create post while offline
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('New Post (Repository)'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Offline Integration Post');
    await tester.enterText(find.widgetWithText(TextField, 'Author'), 'E2E Tester');
    await tester.enterText(find.widgetWithText(TextField, 'Content'), 'Created without active network connectivity');

    await tester.tap(find.text('Save through Repository'));
    await tester.pumpAndSettle();

    expect(find.text('Offline Integration Post'), findsOneWidget);
    expect(find.text('💾 Local Disk (Saved Offline)'), findsOneWidget);

    // 7. Toggle Network back to ONLINE
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();
    expect(find.text('Network: ONLINE'), findsOneWidget);
    expect(repository.isOnline, isTrue);

    // 8. Force Network Refresh to re-fetch online feed
    await tester.tap(refreshBtn);
    await tester.pumpAndSettle();

    expect(find.text('Multi-Tier Caching in Repository Pattern'), findsOneWidget);
    expect(find.text('🌐 Remote Cloud API (L3)'), findsWidgets);
  });
}
