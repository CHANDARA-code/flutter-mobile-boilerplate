import 'package:flutter/material.dart';
import 'features/posts/data/datasources/post_local_data_source.dart';
import 'features/posts/data/datasources/post_remote_data_source.dart';
import 'features/posts/data/repositories/post_repository_impl.dart';
import 'features/posts/domain/usecases/create_post.dart';
import 'features/posts/domain/usecases/get_posts.dart';
import 'features/posts/presentation/controllers/post_controller.dart';
import 'features/posts/presentation/views/post_screen.dart';

void main() {
  // --- Composition Root (Dependency Injection) ---
  
  // 1. Data Layer
  final remoteDataSource = PostRemoteDataSourceImpl();
  final localDataSource = PostLocalDataSourceImpl();
  final repository = PostRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
  );

  // 2. Domain Layer
  final getPostsUseCase = GetPostsUseCase(repository);
  final createPostUseCase = CreatePostUseCase(repository);

  // 3. Presentation Layer
  final controller = CleanPostController(
    getPostsUseCase: getPostsUseCase,
    createPostUseCase: createPostUseCase,
    postRepository: repository,
  );

  runApp(CleanArchApp(controller: controller));
}

class CleanArchApp extends StatelessWidget {
  final CleanPostController controller;

  const CleanArchApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Clean Architecture',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: CleanPostScreen(controller: controller),
    );
  }
}

