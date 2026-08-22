import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/observability/analytics_service.dart';
import 'package:repository_pattern/core/observability/crashlytics_service.dart';
import 'package:repository_pattern/core/observability/observability_service.dart';

void main() {
  group('Challenge 3 - Observability High-Volume & Stress Tests', () {
    test('High volume event ingestion: handles 10,000 analytics events without failure', () async {
      final analytics = InMemoryAnalyticsService();
      await analytics.initialize();

      const totalEvents = 10000;
      for (int i = 0; i < totalEvents; i++) {
        await analytics.logEvent(
          name: 'event_$i',
          parameters: {
            'index': i,
            'batch': i ~/ 100,
            'isEven': i % 2 == 0,
          },
        );
      }

      expect(analytics.eventCount, equals(totalEvents));
      expect(analytics.hasEvent('event_0', parameters: {'index': 0, 'batch': 0, 'isEven': true}), isTrue);
      expect(analytics.hasEvent('event_9999', parameters: {'index': 9999, 'batch': 99, 'isEven': false}), isTrue);
      expect(analytics.hasEvent('event_nonexistent'), isFalse);

      analytics.clear();
      expect(analytics.eventCount, equals(0));
    });

    test('High volume crash reporting & breadcrumbs: handles 5,000 errors and logs', () async {
      final crashlytics = InMemoryCrashlyticsService();
      await crashlytics.initialize();

      const totalErrors = 5000;
      for (int i = 0; i < totalErrors; i++) {
        await crashlytics.log('Breadcrumb trace step #$i');
        if (i % 5 == 0) {
          await crashlytics.recordError(
            FormatException('Error at iteration $i'),
            StackTrace.current,
            reason: 'Stress testing iteration $i',
            fatal: i % 100 == 0,
          );
        }
      }

      expect(crashlytics.logs.length, equals(totalErrors));
      expect(crashlytics.errorCount, equals(totalErrors ~/ 5));
      expect(crashlytics.hasRecordedError(FormatException), isTrue);

      crashlytics.clear();
      expect(crashlytics.logs.isEmpty, isTrue);
      expect(crashlytics.errorCount, equals(0));
    });

    test('Concurrent asynchronous telemetry logging handles race conditions gracefully', () async {
      final service = InMemoryObservabilityService();
      await service.initialize();

      const numConcurrent = 200;
      final futures = <Future<void>>[];

      for (int i = 0; i < numConcurrent; i++) {
        final id = i;
        futures.add(Future(() async {
          service.trackScreen('Screen_$id');
          service.trackAction('Action_$id', metadata: {'worker_id': id});
          service.logBreadcrumb('Breadcrumb_$id', category: 'Concurrent');
          service.recordException(Exception('Concurrent exception $id'));
        }),);
      }

      await Future.wait(futures);

      expect(service.analytics.recordedScreens.length, equals(numConcurrent));
      expect(service.analytics.eventCount, equals(numConcurrent));
      expect(service.breadcrumbs.length, equals(numConcurrent * 3)); // trackScreen + trackAction + logBreadcrumb
      expect(service.crashlytics.errorCount, equals(numConcurrent));

      service.clear();
      expect(service.analytics.eventCount, equals(0));
      expect(service.crashlytics.errorCount, equals(0));
      expect(service.breadcrumbs.isEmpty, isTrue);
    });

    test('Collection toggle properly stops logs and errors from accumulating in crashlytics', () async {
      final crashlytics = InMemoryCrashlyticsService();
      await crashlytics.initialize();

      await crashlytics.log('Active Log 1');
      await crashlytics.recordError(Exception('Active Error 1'), null);
      expect(crashlytics.logs.length, 1);
      expect(crashlytics.errorCount, 1);

      // Disable collection
      await crashlytics.setCrashlyticsCollectionEnabled(false);
      for (int i = 0; i < 1000; i++) {
        await crashlytics.log('Disabled Log $i');
        await crashlytics.recordError(Exception('Disabled Error $i'), null);
      }

      // Counts should remain unchanged
      expect(crashlytics.logs.length, 1);
      expect(crashlytics.errorCount, 1);

      // Re-enable collection
      await crashlytics.setCrashlyticsCollectionEnabled(true);
      await crashlytics.log('Active Log 2');
      expect(crashlytics.logs.length, 2);
    });
  });
}
