import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/env/app_env.dart';
import 'package:repository_pattern/core/env/env_dev.dart';
import 'package:repository_pattern/core/env/env_prod.dart';
import 'package:repository_pattern/core/env/env_uat.dart';
import 'package:repository_pattern/core/flavors/flavor_config.dart';

void main() {
  group('AppEnv Unit Tests', () {
    test('EnvDev exposes correct dev configurations and un-obfuscated values', () {
      const env = EnvDev();
      expect(env.flavor, AppFlavor.dev);
      expect(env.environmentName, 'Development');
      expect(env.appTitle, 'Enterprise App (Dev)');
      expect(env.apiBaseUrl, 'https://jsonplaceholder.typicode.com');
      expect(env.authTokenHeader, 'Authorization');
      expect(env.apiKey, 'dev_sec_89f1a23b7c');
      expect(env.enableHttpLogging, isTrue);
      expect(env.enableCrashlytics, isFalse);
      expect(env.enableAnalytics, isFalse);
      expect(env.enableOfflineCache, isTrue);
      expect(env.cacheTtlSeconds, 30);
      expect(env.connectTimeoutMs, 5000);
      expect(env.receiveTimeoutMs, 5000);
    });

    test('EnvUat exposes correct UAT configurations and un-obfuscated values', () {
      const env = EnvUat();
      expect(env.flavor, AppFlavor.uat);
      expect(env.environmentName, 'UAT');
      expect(env.appTitle, 'Enterprise App (UAT)');
      expect(env.apiBaseUrl, 'https://uat.api.enterprise.com/v1');
      expect(env.authTokenHeader, 'Authorization');
      expect(env.apiKey, 'uat_sec_99b3c41e8d');
      expect(env.enableHttpLogging, isTrue);
      expect(env.enableCrashlytics, isTrue);
      expect(env.enableAnalytics, isTrue);
      expect(env.enableOfflineCache, isTrue);
      expect(env.cacheTtlSeconds, 60);
      expect(env.connectTimeoutMs, 10000);
      expect(env.receiveTimeoutMs, 10000);
    });

    test('EnvProd exposes correct Production configurations and un-obfuscated values', () {
      const env = EnvProd();
      expect(env.flavor, AppFlavor.prod);
      expect(env.environmentName, 'Production');
      expect(env.appTitle, 'Enterprise App');
      expect(env.apiBaseUrl, 'https://api.enterprise.com/v1');
      expect(env.authTokenHeader, 'Authorization');
      expect(env.apiKey, 'prod_sec_01e4f99a2c');
      expect(env.enableHttpLogging, isFalse);
      expect(env.enableCrashlytics, isTrue);
      expect(env.enableAnalytics, isTrue);
      expect(env.enableOfflineCache, isTrue);
      expect(env.cacheTtlSeconds, 120);
      expect(env.connectTimeoutMs, 15000);
      expect(env.receiveTimeoutMs, 15000);
    });

    test('AppEnv.forFlavor resolves matching environment instances', () {
      expect(AppEnv.forFlavor(AppFlavor.dev), isA<EnvDev>());
      expect(AppEnv.forFlavor(AppFlavor.uat), isA<EnvUat>());
      expect(AppEnv.forFlavor(AppFlavor.prod), isA<EnvProd>());
    });

    test('AppEnv encrypt and decrypt roundtrip matches verbatim', () {
      const plain = 'super_secret_enterprise_token_123!';
      final key = [0x12, 0x34, 0x56, 0x78];
      final encrypted = AppEnv.encrypt(plain, key);
      final decrypted = AppEnv.decrypt(encrypted, key);

      expect(decrypted, equals(plain));
      expect(encrypted, isNot(equals(plain.codeUnits)));
    });
  });
}
