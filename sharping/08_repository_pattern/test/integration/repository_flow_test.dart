import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/app.dart';
import 'package:repository_pattern/datasources/post_local_datasource.dart';
import 'package:repository_pattern/datasources/post_memory_cache.dart';
import 'package:repository_pattern/datasources/post_remote_datasource.dart';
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
    expect(find.text('Organization Boilerplate'), findsOneWidget);
    expect(find.text('Online Mode (Cloud L3 Active)'), findsOneWidget);

    // 3. Clear L1 RAM Cache
    final clearBtn = find.byIcon(Icons.cleaning_services_outlined);
    await tester.tap(clearBtn);
    await tester.pumpAndSettle();
    expect(find.text('L1 Memory Cache cleared. Next fetch reads from Disk or API.'), findsOneWidget);

    // 4. Toggle Network to OFFLINE
    final switchFinder = find.byType(Switch);
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();
    expect(find.text('Offline Mode (Local L2 Disk Fallback)'), findsOneWidget);
    expect(repository.isOnline, isFalse);

    // 5. Toggle Network back to ONLINE
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();
    expect(find.text('Online Mode (Cloud L3 Active)'), findsOneWidget);
    expect(repository.isOnline, isTrue);
  });
}
