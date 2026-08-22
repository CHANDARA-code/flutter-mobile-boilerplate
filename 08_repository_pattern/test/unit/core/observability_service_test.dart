import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/observability/analytics_service.dart';
import 'package:repository_pattern/core/observability/crashlytics_service.dart';
import 'package:repository_pattern/core/observability/observability_service.dart';

void main() {
  group('Observability Services Unit Tests', () {
    late InMemoryCrashlyticsService crashlytics;
    late InMemoryAnalyticsService analytics;
    late AppObservabilityService observability;

    setUp(() {
      crashlytics = InMemoryCrashlyticsService();
      analytics = InMemoryAnalyticsService();
      observability = AppObservabilityService(
        crashlytics: crashlytics,
        analytics: analytics,
      );
    });

    test('AppObservabilityService initializes underlying services', () async {
      await observability.initialize();
      expect(crashlytics.isInitialized, isTrue);
      expect(analytics.isInitialized, isTrue);
    });

    test('recordException dispatches non-fatal error to crashlytics', () {
      const exception = FormatException('Bad payload');
      final stack = StackTrace.current;

      observability.recordException(exception, stack, 'Parsing error');

      expect(crashlytics.errorCount, 1);
      final recorded = crashlytics.recordedErrors.first;
      expect(recorded.exception, exception);
      expect(recorded.reason, 'Parsing error');
      expect(recorded.fatal, isFalse);
      expect(crashlytics.hasRecordedError(FormatException), isTrue);
    });

    test('trackScreen records screen in analytics and logs breadcrumb in crashlytics', () {
      observability.trackScreen('PostFeedScreen');

      expect(analytics.hasScreen('PostFeedScreen'), isTrue);
      expect(analytics.recordedScreens.first.screenName, 'PostFeedScreen');
      expect(crashlytics.logs.any((l) => l.contains('Navigated to screen: PostFeedScreen')), isTrue);
    });

    test('trackAction logs event with parameters in analytics and breadcrumb in crashlytics', () {
      observability.trackAction('post_created', metadata: {'id': 42, 'title': 'Test Post'});

      expect(analytics.hasEvent('post_created', parameters: {'id': 42, 'title': 'Test Post'}), isTrue);
      expect(crashlytics.logs.any((l) => l.contains('User action: post_created')), isTrue);
    });

    test('logBreadcrumb formats category prefix correctly', () {
      observability.logBreadcrumb('Database compaction started', category: 'Database');
      expect(crashlytics.logs.contains('[Database] Database compaction started'), isTrue);
    });

    test('InMemoryObservabilityService maintains structured breadcrumbs and clear state', () {
      final inMemoryObs = InMemoryObservabilityService();
      inMemoryObs.trackAction('cache_cleared', metadata: {'l1Only': true});

      expect(inMemoryObs.breadcrumbs.length, 1);
      expect(inMemoryObs.breadcrumbs.first.category, 'Action');
      expect(inMemoryObs.analytics.eventCount, 1);

      inMemoryObs.clear();
      expect(inMemoryObs.breadcrumbs.isEmpty, isTrue);
      expect(inMemoryObs.analytics.eventCount, 0);
      expect(inMemoryObs.crashlytics.errorCount, 0);
    });

    test('InMemoryCrashlyticsService handles user and keys correctly', () async {
      final crash = InMemoryCrashlyticsService();
      await crash.setUserId('user_123');
      await crash.setCustomKey('tier', 'premium');

      expect(crash.currentUserId, 'user_123');
      expect(crash.customKeys['tier'], 'premium');

      await crash.setCrashlyticsCollectionEnabled(false);
      await crash.log('ignored log');
      await crash.recordError(Exception('ignored'), null);

      expect(crash.logs.isEmpty, isTrue);
      expect(crash.recordedErrors.isEmpty, isTrue);
    });

    test('InMemoryAnalyticsService handles user properties correctly', () async {
      final anal = InMemoryAnalyticsService();
      await anal.setUserId('user_456');
      await anal.setUserProperty(name: 'role', value: 'admin');

      expect(anal.currentUserId, 'user_456');
      expect(anal.userProperties['role'], 'admin');

      await anal.resetAnalyticsData();
      expect(anal.currentUserId, isNull);
      expect(anal.userProperties.isEmpty, isTrue);
    });

    test('NoOp services execute safely without throwing or mutating state', () async {
      final noOpCrash = NoOpCrashlyticsService();
      final noOpAnalytics = NoOpAnalyticsService();

      await expectLater(noOpCrash.initialize(), completes);
      await expectLater(noOpCrash.recordError(Exception('test'), StackTrace.current), completes);
      await expectLater(noOpCrash.log('test'), completes);
      await expectLater(noOpCrash.setUserId('123'), completes);
      await expectLater(noOpCrash.setCustomKey('k', 'v'), completes);
      await expectLater(noOpCrash.setCrashlyticsCollectionEnabled(false), completes);

      await expectLater(noOpAnalytics.initialize(), completes);
      await expectLater(noOpAnalytics.logEvent(name: 'test'), completes);
      await expectLater(noOpAnalytics.setCurrentScreen(screenName: 'screen'), completes);
      await expectLater(noOpAnalytics.setUserId('user'), completes);
      await expectLater(noOpAnalytics.setUserProperty(name: 'prop', value: 'val'), completes);
      await expectLater(noOpAnalytics.resetAnalyticsData(), completes);
    });

    test('Console services execute safely without throwing', () async {
      final consoleCrash = ConsoleCrashlyticsService();
      final consoleAnalytics = ConsoleAnalyticsService();

      await expectLater(consoleCrash.initialize(), completes);
      await expectLater(consoleCrash.recordError(Exception('test'), StackTrace.current, fatal: true), completes);
      await expectLater(consoleCrash.log('test'), completes);
      await expectLater(consoleCrash.setUserId('123'), completes);
      await expectLater(consoleCrash.setCustomKey('k', 'v'), completes);
      await expectLater(consoleCrash.setCrashlyticsCollectionEnabled(true), completes);

      await expectLater(consoleAnalytics.initialize(), completes);
      await expectLater(consoleAnalytics.logEvent(name: 'test', parameters: {'a': 1}), completes);
      await expectLater(consoleAnalytics.setCurrentScreen(screenName: 'screen'), completes);
      await expectLater(consoleAnalytics.setUserId('user'), completes);
      await expectLater(consoleAnalytics.setUserProperty(name: 'prop', value: 'val'), completes);
      await expectLater(consoleAnalytics.resetAnalyticsData(), completes);
    });
  });
}
