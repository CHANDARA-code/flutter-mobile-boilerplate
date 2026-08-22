import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Clean Architecture Architectural Integrity Contract', () {
    test('Domain layer and Core error layer must be 100% Pure Dart with zero Flutter UI or HTTP dependencies', () {
      final prohibitedPatterns = [
        'package:flutter/',
        'package:flutter_test/',
        'package:http/',
        'package:dio/',
        'dart:ui',
      ];

      final domainDirs = [
        Directory('lib/core'),
        Directory('lib/features/posts/domain'),
      ];

      int filesInspected = 0;

      for (final dir in domainDirs) {
        expect(dir.existsSync(), isTrue, reason: 'Directory ${dir.path} must exist');

        final dartFiles = dir
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))
            .toList();

        expect(dartFiles, isNotEmpty, reason: 'Directory ${dir.path} must contain Dart source files');

        for (final file in dartFiles) {
          filesInspected++;
          final content = file.readAsStringSync();

          for (final pattern in prohibitedPatterns) {
            expect(
              content.contains(pattern),
              isFalse,
              reason: 'Architecture Violation: File ${file.path} contains forbidden import "$pattern". '
                  'Domain and Core layers must remain pure Dart without UI or HTTP coupling.',
            );
          }
        }
      }

      expect(filesInspected, greaterThanOrEqualTo(4),
          reason: 'Expected at least 4 files inspected (failures.dart, post.dart, post_repository.dart, use cases)');
    });

    test('Domain layer files must not import Data or Presentation layer files', () {
      final domainDir = Directory('lib/features/posts/domain');
      final dartFiles = domainDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));

      for (final file in dartFiles) {
        final content = file.readAsStringSync();
        expect(content.contains('/data/'), isFalse,
            reason: 'Domain file ${file.path} must NOT import from Data layer');
        expect(content.contains('/presentation/'), isFalse,
            reason: 'Domain file ${file.path} must NOT import from Presentation layer');
      }
    });
  });
}
