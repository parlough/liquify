import 'package:liquify/src/roots/paths.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

const _extensions = ['.liquid', '.html'];

void main() {
  group('candidateFilePaths with POSIX paths', () {
    final context = p.Context(style: p.Style.posix, current: '/work');
    Iterable<String> candidates(String path) =>
        candidateFilePaths(context, '/templates', path, _extensions);

    test('tries the path, then each extension if it has none', () {
      expect(candidates('partials/header'), [
        '/templates/partials/header',
        '/templates/partials/header.liquid',
        '/templates/partials/header.html',
      ]);
      expect(candidates('page.html'), ['/templates/page.html']);
    });

    test('normalizes the path', () {
      expect(candidates('./partials//header.html'), [
        '/templates/partials/header.html',
      ]);
      expect(candidates('partials/../page.html'), ['/templates/page.html']);
    });

    test('returns none for an absolute path', () {
      for (final path in ['/templates/page', '/secret']) {
        expect(candidates(path), isEmpty, reason: path);
      }
    });

    test('returns none for a path that can only name a directory', () {
      for (final path in ['', '.', '..', 'partials/', 'partials/..']) {
        expect(candidates(path), isEmpty, reason: path);
      }
    });

    test('excludes paths outside of the base path', () {
      for (final path in [
        '../secret',
        'partials/../../secret',
        '../templates-private/secret',
        '../templates/page',
      ]) {
        expect(candidates(path), isEmpty, reason: path);
      }
    });
  });

  group('candidateFilePaths with Windows paths', () {
    final context = p.Context(style: p.Style.windows, current: r'C:\work');
    Iterable<String> candidates(String path) =>
        candidateFilePaths(context, r'C:\templates', path, _extensions);

    test('accepts either separator', () {
      for (final path in ['partials/header', r'partials\header']) {
        expect(candidates(path), [
          r'C:\templates\partials\header',
          r'C:\templates\partials\header.liquid',
          r'C:\templates\partials\header.html',
        ], reason: path);
      }
    });

    test('returns none for an absolute path', () {
      for (final path in [
        r'C:\templates\page',
        'C:/templates/page',
        r'\templates\page',
        '/templates/page',
        r'D:\secret',
      ]) {
        expect(candidates(path), isEmpty, reason: path);
      }
    });

    test('returns none for a path ending in either separator', () {
      for (final path in ['partials/', r'partials\']) {
        expect(candidates(path), isEmpty, reason: path);
      }
    });

    test('excludes paths outside of the base path', () {
      for (final path in [
        '../secret',
        r'..\secret',
        r'partials\..\..\secret',
        r'..\templates\page',
      ]) {
        expect(candidates(path), isEmpty, reason: path);
      }
    });
  });
}
