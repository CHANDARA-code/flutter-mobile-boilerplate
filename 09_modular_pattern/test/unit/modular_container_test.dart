import 'package:flutter_test/flutter_test.dart';
import 'package:modular_pattern/core/modular_core.dart';

class SampleService {
  final String name;
  SampleService(this.name);
}

class TransientService {
  final int id;
  TransientService(this.id);
}

void main() {
  group('ModularContainer (DI Service Locator)', () {
    late ModularContainer container;

    setUp(() {
      container = ModularContainer();
    });

    test('registerSingleton returns identical instance on repeated get calls', () {
      final serviceInstance = SampleService('SingletonAlpha');
      container.registerSingleton<SampleService>(serviceInstance);

      expect(container.isRegistered<SampleService>(), isTrue);

      final retrieved1 = container.get<SampleService>();
      final retrieved2 = container.get<SampleService>();

      expect(retrieved1, same(serviceInstance));
      expect(retrieved2, same(serviceInstance));
      expect(retrieved1.name, equals('SingletonAlpha'));
    });

    test('registerFactory returns a fresh instance on every get call', () {
      int counter = 0;
      container.registerFactory<TransientService>(() => TransientService(++counter));

      expect(container.isRegistered<TransientService>(), isTrue);

      final instance1 = container.get<TransientService>();
      final instance2 = container.get<TransientService>();

      expect(instance1, isNot(same(instance2)));
      expect(instance1.id, equals(1));
      expect(instance2.id, equals(2));
    });

    test('isRegistered returns false for unregistered types', () {
      expect(container.isRegistered<String>(), isFalse);
    });

    test('get throws exception with descriptive message when type is not registered', () {
      expect(
        () => container.get<double>(),
        throwsA(predicate<Exception>((e) =>
            e.toString().contains('ModularContainer: Type double not registered'))),
      );
    });
  });
}
