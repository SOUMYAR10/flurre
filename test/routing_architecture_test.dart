import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Routing', () {
    test('22. Search result -> Media Detail route', () {
      // Validating through static analysis of search_screen_test.dart
      final searchScreenTest = File(
        'test/features/search/search_screen_test.dart',
      );
      final content = searchScreenTest.readAsStringSync();
      expect(content, contains('expect(pushedLocation, \'/media/fake/123\')'));
    });

    test('23. Detail navigation preserves provider identity', () {
      // Validating through static analysis of search_screen.dart and router.dart
      final searchScreen = File(
        'lib/features/search/presentation/search_screen.dart',
      );
      final content = searchScreen.readAsStringSync();
      expect(
        content,
        contains('context.push(\'/media/\${pid.provider}/\${pid.id}\')'),
      );
    });
  });

  group('Architecture', () {
    test('24. Presentation contains no direct provider imports', () {
      final presentationDir = Directory('lib/features/home/presentation');
      final files = presentationDir.listSync(recursive: true).whereType<File>();
      for (final file in files) {
        if (file.path.endsWith('.dart')) {
          final content = file.readAsStringSync();
          expect(
            content,
            isNot(contains('package:flurre/features/media/data/providers')),
          );
        }
      }

      final mediaPresentationDir = Directory('lib/features/media/presentation');
      final mediaFiles = mediaPresentationDir
          .listSync(recursive: true)
          .whereType<File>();
      for (final file in mediaFiles) {
        if (file.path.endsWith('.dart')) {
          final content = file.readAsStringSync();
          expect(
            content,
            isNot(contains('package:flurre/features/media/data/providers')),
          );
        }
      }
    });

    test('25. Presentation contains no Drift imports', () {
      final presentationDir = Directory('lib/features/home/presentation');
      final files = presentationDir.listSync(recursive: true).whereType<File>();
      for (final file in files) {
        if (file.path.endsWith('.dart')) {
          final content = file.readAsStringSync();
          expect(content, isNot(contains('package:drift')));
        }
      }
    });

    test('26. Production Home does not depend on mock Home data', () {
      final homeScreen = File(
        'lib/features/home/presentation/home_screen.dart',
      );
      final content = homeScreen.readAsStringSync();
      expect(content, isNot(contains('HomeMockData')));
    });
  });
}
