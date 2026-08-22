import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/core/flavors/flavor_banner.dart';
import 'package:repository_pattern/core/flavors/flavor_config.dart';
import 'package:repository_pattern/core/observability/observability_service.dart';
import 'package:repository_pattern/core/services/app_toast_service.dart';
import 'package:repository_pattern/datasources/post_local_datasource.dart';
import 'package:repository_pattern/datasources/post_memory_cache.dart';
import 'package:repository_pattern/datasources/post_remote_datasource.dart';
import 'package:repository_pattern/l10n/app_localizations.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/post_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase_screen.dart';
import 'package:repository_pattern/presentation/views/post_feed_screen.dart';
import 'package:repository_pattern/repositories/post_repository.dart';
import 'package:repository_pattern/repositories/post_repository_impl.dart';

/// Root enterprise application widget wired with Provider & Design System
class RepositoryApp extends StatelessWidget {

  const RepositoryApp({
    super.key,
    this.flavorConfig,
    this.observabilityService,
    this.repository,
    this.home,
  });
  final FlavorConfig? flavorConfig;
  final IObservabilityService? observabilityService;
  final PostRepository? repository;
  final Widget? home;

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
        ChangeNotifierProvider<LocaleViewModel>(
          create: (_) => LocaleViewModel(),
        ),
        ChangeNotifierProvider<PostViewModel>(
          create: (_) => PostViewModel(repository: activeRepo),
        ),
      ],
      child: Consumer2<ThemeViewModel, LocaleViewModel>(
        builder: (context, themeVm, localeVm, _) {
          return MaterialApp(
            title: title,
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: AppToastService.messengerKey,
            builder: FlavorBanner.builder(),
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeVm.themeMode,
            locale: localeVm.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: home ?? const PostFeedScreen(),
            routes: {
              DesignSystemShowcaseScreen.routeName: (context) =>
                  const DesignSystemShowcaseScreen(),
            },
          );
        },
      ),
    );
  }
}

