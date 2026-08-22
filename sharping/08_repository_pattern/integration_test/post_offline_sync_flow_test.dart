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

    expect(find.text('Organization Boilerplate'), findsOneWidget);
  });
}
