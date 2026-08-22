import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/design_system/theme/app_theme.dart';
import 'core/flavors/flavor_banner.dart';
import 'core/flavors/flavor_config.dart';
import 'core/observability/observability_service.dart';
import 'datasources/post_local_datasource.dart';
import 'datasources/post_memory_cache.dart';
import 'datasources/post_remote_datasource.dart';
import 'presentation/view_models/post_view_model.dart';
import 'presentation/view_models/theme_view_model.dart';
import 'presentation/views/post_feed_screen.dart';
import 'repositories/post_repository.dart';
import 'repositories/post_repository_impl.dart';

/// Root enterprise application widget wired with Provider & Design System
class RepositoryApp extends StatelessWidget {
  final FlavorConfig? flavorConfig;
  final IObservabilityService? observabilityService;
  final PostRepository? repository;
  final Widget? home;

  const RepositoryApp({
    super.key,
    this.flavorConfig,
    this.observabilityService,
    this.repository,
    this.home,
  });

  @override
  Widget build(BuildContext context) {
    final title = FlavorConfig.isInitialized
        ? FlavorConfig.appTitle
        : 'Repository Pattern Boilerplate';

    // Default repository if not injected
    final activeRepo = repository ??
        PostRepositoryImpl(
          remoteDataSource: PostRemoteDataSource(),
          localDataSource: PostLocalDataSource(),
          memoryCache: PostMemoryCache(ttl: const Duration(seconds: 30)),
        );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeViewModel>(
          create: (_) => ThemeViewModel(),
        ),
        ChangeNotifierProvider<PostViewModel>(
          create: (_) => PostViewModel(repository: activeRepo),
        ),
      ],
      child: Consumer<ThemeViewModel>(
        builder: (context, themeVm, _) {
          return MaterialApp(
            title: title,
            debugShowCheckedModeBanner: false,
            builder: FlavorBanner.builder(),
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeVm.themeMode,
            home: home ?? const PostFeedScreen(),
          );
        },
      ),
    );
  }
}
