import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'analytics_service.dart';
import 'crashlytics_service.dart';

/// Centralized observability service facade coordinating crashlytics and analytics.
abstract class IObservabilityService {
  ICrashlyticsService get crashlytics;
  IAnalyticsService get analytics;

  Future<void> initialize();
  void logBreadcrumb(
    String message, {
    String? category,
    Map<String, dynamic>? data,
  });
  void recordException(
    dynamic exception, [
    StackTrace? stackTrace,
    String? reason,
  ]);
  void trackScreen(String screenName);
  void trackAction(String actionName, {Map<String, dynamic>? metadata});
  void setupFlutterErrorHandling();
}

/// Standard production implementation of observability service.
class AppObservabilityService implements IObservabilityService {
  @override
  final ICrashlyticsService crashlytics;

  @override
  final IAnalyticsService analytics;

  AppObservabilityService({
    required this.crashlytics,
    required this.analytics,
  });

  /// Factory for console-based observability (Dev / UAT).
  factory AppObservabilityService.console() {
    return AppObservabilityService(
      crashlytics: ConsoleCrashlyticsService(),
      analytics: ConsoleAnalyticsService(),
    );
  }

  /// Factory for no-op observability (Disabled mode / Prod fallback).
  factory AppObservabilityService.noOp() {
    return AppObservabilityService(
      crashlytics: NoOpCrashlyticsService(),
      analytics: NoOpAnalyticsService(),
    );
  }

  @override
  Future<void> initialize() async {
    await crashlytics.initialize();
    await analytics.initialize();
  }

  @override
  void logBreadcrumb(
    String message, {
    String? category,
    Map<String, dynamic>? data,
  }) {
    final formatted = category != null ? '[$category] $message' : message;
    crashlytics.log(formatted);
  }

  @override
  void recordException(
    dynamic exception, [
    StackTrace? stackTrace,
    String? reason,
  ]) {
    crashlytics.recordError(
      exception,
      stackTrace ?? StackTrace.current,
      reason: reason,
      fatal: false,
    );
  }

  @override
  void trackScreen(String screenName) {
    analytics.setCurrentScreen(screenName: screenName);
    logBreadcrumb('Navigated to screen: $screenName', category: 'Navigation');
  }

  @override
  void trackAction(String actionName, {Map<String, dynamic>? metadata}) {
    analytics.logEvent(name: actionName, parameters: metadata);
    logBreadcrumb(
      'User action: $actionName',
      category: 'Action',
      data: metadata,
    );
  }

  @override
  void setupFlutterErrorHandling() {
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      crashlytics.recordError(
        details.exception,
        details.stack,
        reason: details.context,
        fatal: true,
      );
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
  }
}

/// Type alias for backward compatibility.
typedef ObservabilityServiceImpl = AppObservabilityService;

/// Breadcrumb item record for testing inspection.
class BreadcrumbRecord {
  final String message;
  final String? category;
  final Map<String, dynamic>? data;
  final DateTime timestamp;

  BreadcrumbRecord({
    required this.message,
    this.category,
    this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

/// Fully hermetic in-memory observability service for Unit & Widget test suites.
class InMemoryObservabilityService implements IObservabilityService {
  @override
  final InMemoryCrashlyticsService crashlytics;

  @override
  final InMemoryAnalyticsService analytics;

  final List<BreadcrumbRecord> breadcrumbs = [];

  InMemoryObservabilityService({
    InMemoryCrashlyticsService? crashlytics,
    InMemoryAnalyticsService? analytics,
  })  : crashlytics = crashlytics ?? InMemoryCrashlyticsService(),
        analytics = analytics ?? InMemoryAnalyticsService();

  @override
  Future<void> initialize() async {
    await crashlytics.initialize();
    await analytics.initialize();
  }

  @override
  void logBreadcrumb(
    String message, {
    String? category,
    Map<String, dynamic>? data,
  }) {
    breadcrumbs.add(
      BreadcrumbRecord(
        message: message,
        category: category,
        data: data,
      ),
    );
    final formatted = category != null ? '[$category] $message' : message;
    crashlytics.log(formatted);
  }

  @override
  void recordException(
    dynamic exception, [
    StackTrace? stackTrace,
    String? reason,
  ]) {
    crashlytics.recordError(
      exception,
      stackTrace ?? StackTrace.current,
      reason: reason,
      fatal: false,
    );
  }

  @override
  void trackScreen(String screenName) {
    analytics.setCurrentScreen(screenName: screenName);
    logBreadcrumb('Navigated to screen: $screenName', category: 'Navigation');
  }

  @override
  void trackAction(String actionName, {Map<String, dynamic>? metadata}) {
    analytics.logEvent(name: actionName, parameters: metadata);
    logBreadcrumb(
      'User action: $actionName',
      category: 'Action',
      data: metadata,
    );
  }

  @override
  void setupFlutterErrorHandling() {
    // Registered without side effects in tests
  }

  void clear() {
    crashlytics.clear();
    analytics.clear();
    breadcrumbs.clear();
  }
}
