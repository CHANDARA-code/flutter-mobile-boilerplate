import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'app.dart';
import 'core/env/app_env.dart';
import 'core/flavors/flavor_config.dart';
import 'core/observability/observability_service.dart';

/// Centralized application bootstrap routine across all flavors.
/// Accepts a widget [builder] and target [flavor].
Future<void> bootstrap(
  FutureOr<Widget> Function() builder, {
  required AppFlavor flavor,
  AppEnv? env,
  IObservabilityService? observabilityService,
  bool? showBanner,
  BannerLocation bannerLocation = BannerLocation.topStart,
  Map<String, dynamic> customValues = const {},
}) async {
  // 1. Ensure Flutter engine bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Resolve environment configuration
  final appEnv = env ?? AppEnv.forFlavor(flavor);

  // 3. Initialize global FlavorConfig
  FlavorConfig.initialize(
    flavor: flavor,
    env: appEnv,
    showBanner: showBanner,
    bannerLocation: bannerLocation,
    customValues: customValues,
  );

  // 4. Initialize Observability & Crash Reporting
  final observability = observabilityService ??
      (appEnv.enableCrashlytics || appEnv.enableAnalytics
          ? AppObservabilityService.console()
          : AppObservabilityService.console());
  await observability.initialize();

  // 5. Attach Global Error Handlers
  FlutterError.onError = (FlutterErrorDetails details) {
    observability.crashlytics.recordError(
      details.exception,
      details.stack,
      reason: details.context?.toString() ?? 'Flutter Framework Error',
      fatal: false,
    );
    FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    observability.crashlytics.recordError(
      error,
      stack,
      reason: 'PlatformDispatcher Unhandled Async Error',
      fatal: true,
    );
    return true;
  };

  // 6. Build and mount Root Application
  final rootWidget = await builder();
  runApp(rootWidget);
}

/// Convenience alias for [bootstrap].
Future<void> bootstrapApp({
  required AppFlavor flavor,
  required AppEnv env,
  IObservabilityService? observabilityService,
  Widget? rootWidget,
  bool? showBanner,
  BannerLocation bannerLocation = BannerLocation.topStart,
  Map<String, dynamic> customValues = const {},
}) async {
  await bootstrap(
    () => rootWidget ?? const RepositoryApp(),
    flavor: flavor,
    env: env,
    observabilityService: observabilityService,
    showBanner: showBanner,
    bannerLocation: bannerLocation,
    customValues: customValues,
  );
}
