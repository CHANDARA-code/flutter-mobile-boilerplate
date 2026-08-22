import 'dart:developer' as developer;

/// Crash error entity recorded in memory or sent to crashlytics backend.
class RecordedCrashError {

  RecordedCrashError({
    required this.exception,
    this.stackTrace,
    this.reason,
    this.information = const [],
    this.fatal = false,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
  final dynamic exception;
  final StackTrace? stackTrace;
  final dynamic reason;
  final Iterable<Object> information;
  final bool fatal;
  final DateTime timestamp;
}

/// Abstract contract for Crashlytics error reporting.
abstract class ICrashlyticsService {
  Future<void> initialize();
  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    dynamic reason,
    Iterable<Object> information = const [],
    bool fatal = false,
  });
  Future<void> log(String message);
  Future<void> setUserId(String userId);
  Future<void> setCustomKey(String key, Object value);
  Future<void> setCrashlyticsCollectionEnabled(bool enabled);
}

/// Hermetic In-Memory implementation of Crashlytics service for testing.
class InMemoryCrashlyticsService implements ICrashlyticsService {
  final List<RecordedCrashError> recordedErrors = [];
  final List<String> logs = [];
  final Map<String, Object> customKeys = {};
  String? currentUserId;
  bool isCollectionEnabled = true;
  bool isInitialized = false;

  @override
  Future<void> initialize() async {
    isInitialized = true;
  }

  @override
  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    dynamic reason,
    Iterable<Object> information = const [],
    bool fatal = false,
  }) async {
    if (!isCollectionEnabled) return;
    recordedErrors.add(
      RecordedCrashError(
        exception: exception,
        stackTrace: stack,
        reason: reason,
        information: information,
        fatal: fatal,
      ),
    );
  }

  @override
  Future<void> log(String message) async {
    if (!isCollectionEnabled) return;
    logs.add(message);
  }

  @override
  Future<void> setUserId(String userId) async {
    currentUserId = userId;
  }

  @override
  Future<void> setCustomKey(String key, Object value) async {
    customKeys[key] = value;
  }

  @override
  Future<void> setCrashlyticsCollectionEnabled(bool enabled) async {
    isCollectionEnabled = enabled;
  }

  void clear() {
    recordedErrors.clear();
    logs.clear();
    customKeys.clear();
    currentUserId = null;
  }

  bool hasRecordedError(Type exceptionType) {
    return recordedErrors.any((e) => e.exception.runtimeType == exceptionType);
  }

  int get errorCount => recordedErrors.length;
}

/// Console logging implementation of Crashlytics service for development mode.
class ConsoleCrashlyticsService implements ICrashlyticsService {
  bool isCollectionEnabled = true;

  @override
  Future<void> initialize() async {
    developer.log('Crashlytics initialized (Console Mode)', name: 'Crashlytics');
  }

  @override
  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    dynamic reason,
    Iterable<Object> information = const [],
    bool fatal = false,
  }) async {
    if (!isCollectionEnabled) return;
    final prefix = fatal ? '🔥 [FATAL CRASH]' : '⚠️ [NON-FATAL ERROR]';
    developer.log(
      '$prefix Reason: $reason | Error: $exception',
      name: 'Crashlytics',
      error: exception,
      stackTrace: stack,
    );
  }

  @override
  Future<void> log(String message) async {
    if (!isCollectionEnabled) return;
    developer.log('📝 [BREADCRUMB] $message', name: 'Crashlytics');
  }

  @override
  Future<void> setUserId(String userId) async {
    developer.log('👤 [USER_ID] $userId', name: 'Crashlytics');
  }

  @override
  Future<void> setCustomKey(String key, Object value) async {
    developer.log('🔑 [CUSTOM_KEY] $key = $value', name: 'Crashlytics');
  }

  @override
  Future<void> setCrashlyticsCollectionEnabled(bool enabled) async {
    isCollectionEnabled = enabled;
    developer.log('Collection enabled: $enabled', name: 'Crashlytics');
  }
}

/// No-op implementation of Crashlytics service for production/disabled mode.
class NoOpCrashlyticsService implements ICrashlyticsService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    dynamic reason,
    Iterable<Object> information = const [],
    bool fatal = false,
  }) async {}

  @override
  Future<void> log(String message) async {}

  @override
  Future<void> setUserId(String userId) async {}

  @override
  Future<void> setCustomKey(String key, Object value) async {}

  @override
  Future<void> setCrashlyticsCollectionEnabled(bool enabled) async {}
}
