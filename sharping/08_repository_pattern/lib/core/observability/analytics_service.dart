import 'dart:developer' as developer;

/// Record of an analytics event for inspection and assertions.
class AnalyticsEventRecord {

  AnalyticsEventRecord({
    required this.name,
    this.parameters,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
  final String name;
  final Map<String, dynamic>? parameters;
  final DateTime timestamp;
}

/// Record of a screen view event.
class ScreenViewRecord {

  ScreenViewRecord({
    required this.screenName,
    this.screenClass,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
  final String screenName;
  final String? screenClass;
  final DateTime timestamp;
}

/// Abstract contract for Analytics event and screen telemetry.
abstract class IAnalyticsService {
  Future<void> initialize();
  Future<void> logEvent({
    required String name,
    Map<String, dynamic>? parameters,
  });
  Future<void> setCurrentScreen({
    required String screenName,
    String? screenClassOverride,
  });
  Future<void> setUserId(String? id);
  Future<void> setUserProperty({
    required String name,
    required String? value,
  });
  Future<void> resetAnalyticsData();
}

/// Hermetic in-memory implementation of Analytics service for testing.
class InMemoryAnalyticsService implements IAnalyticsService {
  final List<AnalyticsEventRecord> recordedEvents = [];
  final List<ScreenViewRecord> recordedScreens = [];
  final Map<String, String?> userProperties = {};
  String? currentUserId;
  bool isInitialized = false;

  @override
  Future<void> initialize() async {
    isInitialized = true;
  }

  @override
  Future<void> logEvent({
    required String name,
    Map<String, dynamic>? parameters,
  }) async {
    recordedEvents.add(AnalyticsEventRecord(name: name, parameters: parameters));
  }

  @override
  Future<void> setCurrentScreen({
    required String screenName,
    String? screenClassOverride,
  }) async {
    recordedScreens.add(
      ScreenViewRecord(
        screenName: screenName,
        screenClass: screenClassOverride,
      ),
    );
  }

  @override
  Future<void> setUserId(String? id) async {
    currentUserId = id;
  }

  @override
  Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    userProperties[name] = value;
  }

  @override
  Future<void> resetAnalyticsData() async {
    clear();
  }

  void clear() {
    recordedEvents.clear();
    recordedScreens.clear();
    userProperties.clear();
    currentUserId = null;
  }

  bool hasEvent(String name, {Map<String, dynamic>? parameters}) {
    return recordedEvents.any((e) {
      if (e.name != name) return false;
      if (parameters == null) return true;
      if (e.parameters == null) return false;
      return parameters.entries.every((entry) => e.parameters![entry.key] == entry.value);
    });
  }

  bool hasScreen(String screenName) {
    return recordedScreens.any((s) => s.screenName == screenName);
  }

  int get eventCount => recordedEvents.length;
}

/// Console logging implementation of Analytics service for development.
class ConsoleAnalyticsService implements IAnalyticsService {
  @override
  Future<void> initialize() async {
    developer.log('Analytics initialized (Console Mode)', name: 'Analytics');
  }

  @override
  Future<void> logEvent({
    required String name,
    Map<String, dynamic>? parameters,
  }) async {
    developer.log('📊 [EVENT] $name | Params: $parameters', name: 'Analytics');
  }

  @override
  Future<void> setCurrentScreen({
    required String screenName,
    String? screenClassOverride,
  }) async {
    developer.log(
      '📱 [SCREEN] $screenName (class: $screenClassOverride)',
      name: 'Analytics',
    );
  }

  @override
  Future<void> setUserId(String? id) async {
    developer.log('👤 [USER_ID] $id', name: 'Analytics');
  }

  @override
  Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    developer.log('🏷️ [USER_PROP] $name = $value', name: 'Analytics');
  }

  @override
  Future<void> resetAnalyticsData() async {
    developer.log('🔄 Analytics Data Reset', name: 'Analytics');
  }
}

/// No-op implementation of Analytics service for disabled/production mode.
class NoOpAnalyticsService implements IAnalyticsService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> logEvent({
    required String name,
    Map<String, dynamic>? parameters,
  }) async {}

  @override
  Future<void> setCurrentScreen({
    required String screenName,
    String? screenClassOverride,
  }) async {}

  @override
  Future<void> setUserId(String? id) async {}

  @override
  Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {}

  @override
  Future<void> resetAnalyticsData() async {}
}
