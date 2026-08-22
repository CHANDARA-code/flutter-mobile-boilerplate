import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/tokens/app_haptics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('AppHaptics', () {
    // HapticFeedback calls platform channel. In test env they silently no-op.
    // We verify each method is callable and returns a Future<void> that completes.

    test('selection() completes without error', () async {
      await expectLater(AppHaptics.selection(), completes);
    });

    test('light() completes without error', () async {
      await expectLater(AppHaptics.light(), completes);
    });

    test('medium() completes without error', () async {
      await expectLater(AppHaptics.medium(), completes);
    });

    test('heavy() completes without error', () async {
      await expectLater(AppHaptics.heavy(), completes);
    });

    test('success() completes without error', () async {
      await expectLater(AppHaptics.success(), completes);
    });

    test('error() completes without error', () async {
      await expectLater(AppHaptics.error(), completes);
    });

    test('warning() completes without error', () async {
      await expectLater(AppHaptics.warning(), completes);
    });

    test('longPress() completes without error', () async {
      await expectLater(AppHaptics.longPress(), completes);
    });
  });
}
