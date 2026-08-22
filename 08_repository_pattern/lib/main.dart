import 'package:flutter/material.dart';
import 'datasources/post_local_datasource.dart';
import 'datasources/post_memory_cache.dart';
import 'datasources/post_remote_datasource.dart';
import 'repositories/post_repository_impl.dart';
import 'views/repository_demo_screen.dart';

void main() {
  // Wire up multi-tier repository dependencies
  final memoryCache = PostMemoryCache(ttl: const Duration(seconds: 20));
  final localDiskDb = PostLocalDataSource();
  final remoteCloudApi = PostRemoteDataSource();

  final repository = PostRepositoryImpl(
    remoteDataSource: remoteCloudApi,
    localDataSource: localDiskDb,
    memoryCache: memoryCache,
  );

  runApp(RepositoryApp(repository: repository));
}

class RepositoryApp extends StatelessWidget {
  final PostRepositoryImpl repository;

  const RepositoryApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Repository Pattern',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: RepositoryDemoScreen(repository: repository),
    );
  }
}

