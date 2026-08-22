import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/tokens/tokens.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final List<MethodCall> log = <MethodCall>[];

  setUp(() {
    log.clear();
    AppHaptics.enabled = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (MethodCall methodCall) async {
      log.add(methodCall);
      return null;
    });
  });

  tearDown(() {
    AppHaptics.enabled = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  group('AppHaptics Tests', () {
    test('AppHaptics.enabled defaults to true', () {
      expect(AppHaptics.enabled, isTrue);
    });

    test('AppHaptics.selection invokes selectionClick haptic feedback', () async {
      await AppHaptics.selection();
      expect(log, hasLength(1));
      expect(log.first.method, equals('HapticFeedback.vibrate'));
      expect(log.first.arguments, equals('HapticFeedbackType.selectionClick'));
    });

    test('AppHaptics.light invokes lightImpact haptic feedback', () async {
      await AppHaptics.light();
      expect(log, hasLength(1));
      expect(log.first.method, equals('HapticFeedback.vibrate'));
      expect(log.first.arguments, equals('HapticFeedbackType.lightImpact'));
    });

    test('AppHaptics.medium invokes mediumImpact haptic feedback', () async {
      await AppHaptics.medium();
      expect(log, hasLength(1));
      expect(log.first.method, equals('HapticFeedback.vibrate'));
      expect(log.first.arguments, equals('HapticFeedbackType.mediumImpact'));
    });

    test('AppHaptics.heavy invokes heavyImpact haptic feedback', () async {
      await AppHaptics.heavy();
      expect(log, hasLength(1));
      expect(log.first.method, equals('HapticFeedback.vibrate'));
      expect(log.first.arguments, equals('HapticFeedbackType.heavyImpact'));
    });

    test('AppHaptics.success invokes mediumImpact feedback pattern', () async {
      await AppHaptics.success();
      expect(log, hasLength(1));
      expect(log.first.method, equals('HapticFeedback.vibrate'));
      expect(log.first.arguments, equals('HapticFeedbackType.mediumImpact'));
    });

    test('AppHaptics.warning invokes mediumImpact feedback pattern', () async {
      await AppHaptics.warning();
      expect(log, hasLength(1));
      expect(log.first.method, equals('HapticFeedback.vibrate'));
      expect(log.first.arguments, equals('HapticFeedbackType.mediumImpact'));
    });

    test('AppHaptics.error invokes heavyImpact feedback pattern', () async {
      await AppHaptics.error();
      expect(log, hasLength(1));
      expect(log.first.method, equals('HapticFeedback.vibrate'));
      expect(log.first.arguments, equals('HapticFeedbackType.heavyImpact'));
    });

    test('AppHaptics.vibrate invokes generic vibration feedback', () async {
      await AppHaptics.vibrate();
      expect(log, hasLength(1));
      expect(log.first.method, equals('HapticFeedback.vibrate'));
      expect(log.first.arguments, isNull);
    });

    test('AppHaptics suppresses all calls when enabled is false', () async {
      AppHaptics.enabled = false;

      await AppHaptics.selection();
      await AppHaptics.light();
      await AppHaptics.medium();
      await AppHaptics.heavy();
      await AppHaptics.success();
      await AppHaptics.warning();
      await AppHaptics.error();
      await AppHaptics.vibrate();

      expect(log, isEmpty);
    });

    test('AppHaptics safely absorbs PlatformExceptions without rethrowing', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (MethodCall methodCall) async {
        throw PlatformException(code: 'UNAVAILABLE', message: 'Haptics not supported on device');
      });

      // These should complete normally without throwing
      await AppHaptics.selection();
      await AppHaptics.light();
      await AppHaptics.medium();
      await AppHaptics.heavy();
      await AppHaptics.success();
      await AppHaptics.warning();
      await AppHaptics.error();
      await AppHaptics.vibrate();
    });
  });
}
