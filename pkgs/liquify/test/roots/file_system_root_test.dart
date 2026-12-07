@TestOn('vm')
library;

import 'package:liquify/liquify.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../support/temp_directory.dart';
import 'root_expectations.dart';

void main() {
  /// The temporary directory that contains [base].
  late String temp;

  /// The base directory of the templates.
  late String base;

  late File header;

  setUp(() {
    temp = p.normalize(createTempDirectory().path);
    base = p.join(temp, 'templates');
    writeFile(p.join(base, 'page.liquid'), 'Page');
    header = writeFile(p.join(base, 'partials', 'header.liquid'), 'Header');
    writeFile(p.join(temp, 'secret.liquid'), 'Secret');
    writeFile(p.join(temp, 'templates-private', 'secret.liquid'), 'Secret');
  });

  group('basePath', () {
    test('keeps an absolute, normalized path', () {
      expect(FileSystemRoot(base).basePath, base);
    });

    test('is normalized', () {
      final root = FileSystemRoot(
        p.join(temp, 'other', '..', 'templates') + p.separator,
      );
      expect(root.basePath, base);
    });

    test('resolves a relative path against the working directory', () {
      final root = FileSystemRoot('templates');
      expect(root.basePath, p.normalize(p.join(p.current, 'templates')));
    });

    test('adds the current drive to a Windows path without one', () {
      final root = FileSystemRoot(r'\templates');
      expect(root.basePath, p.join(p.rootPrefix(p.current), 'templates'));
    }, testOn: 'windows');
  });

  test('resolves templates relative to the base path', () async {
    final root = FileSystemRoot(base);
    await expectContent(root, 'partials/header', 'Header', uri: header.uri);
  });

  test('resolves templates under an extended-length Windows path', () async {
    final root = FileSystemRoot(r'\\?\' + base);
    await expectContent(root, 'partials/header', 'Header', uri: header.uri);
  }, testOn: 'windows');

  test('resolves a path that climbs back into the base directory', () async {
    final root = FileSystemRoot(base);
    await expectContent(root, 'partials/../page', 'Page');
  });

  test(
    'treats an absolute path as missing, even inside the base directory',
    () async {
      final root = FileSystemRoot(base, throwOnMissing: true);
      for (final path in [
        p.join(base, 'page'),
        p.join(base, 'page.liquid'),
        p.join(base, 'partials', 'header'),
      ]) {
        await expectNotFound(root, path);
      }
    },
  );

  group('treats a path outside the base directory as missing', () {
    const outsidePaths = [
      '../secret',
      'partials/../../secret',
      '../templates-private/secret',
    ];

    for (final (description, basePath) in [
      ('a normalized base path', () => base),
      ('a trailing separator', () => base + p.separator),
      ('a base path with ..', () => p.join(temp, 'other', '..', 'templates')),
    ]) {
      test('from $description', () async {
        final root = FileSystemRoot(basePath(), throwOnMissing: true);

        await expectContent(root, 'page', 'Page');
        for (final path in outsidePaths) {
          await expectNotFound(root, path);
        }
      });
    }
  });

  test(
    'treats a path that climbs out and back into the base directory as missing',
    () async {
      final root = FileSystemRoot(base, throwOnMissing: true);
      await expectNotFound(root, '../templates/page');
    },
  );

  group('a missing template', () {
    test('resolves to an empty source by default', () async {
      await expectEmpty(FileSystemRoot(base), 'missing');
    });

    test('throws if throwOnMissing is true', () async {
      final root = FileSystemRoot(base, throwOnMissing: true);
      // A directory isn't a template, even at the exact path.
      for (final path in ['missing', 'missing.liquid', 'partials']) {
        await expectNotFound(root, path);
      }
    });
  });
}
