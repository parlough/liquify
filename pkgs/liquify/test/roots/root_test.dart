import 'package:liquify/liquify.dart';
import 'package:test/test.dart';

import 'root_expectations.dart';

/// A custom root that only overrides [resolve],
/// the minimum that a custom root needs.
class _SyncOnlyRoot extends Root {
  final Map<String, String> _templates;

  const _SyncOnlyRoot(this._templates);

  @override
  Source resolve(String path) => switch (_templates[path]) {
    final content? => Source(Uri.parse('test:$path'), content),
    null => throw TemplateNotFoundException(path),
  };
}

/// A custom root that records which of its methods loaded each template.
class _RecordingRoot extends _SyncOnlyRoot {
  final List<String> syncLoads = [];
  final List<String> asyncLoads = [];

  _RecordingRoot(super.templates);

  @override
  Source resolve(String path) {
    syncLoads.add(path);
    return super.resolve(path);
  }

  @override
  Future<Source> resolveAsync(String path) async {
    asyncLoads.add(path);
    return super.resolve(path);
  }
}

void main() {
  test('resolveAsync returns the result of resolve by default', () async {
    const root = _SyncOnlyRoot({'page': 'Page'});

    final source = await root.resolveAsync('page');
    expect(source.uri, Uri.parse('test:page'));
    expect(source.content, 'Page');
    await expectNotFound(root, 'missing');
  });

  for (final tag in ['render', 'include', 'layout']) {
    group('the $tag tag', () {
      test('loads partials from a custom root', () async {
        const root = _SyncOnlyRoot({'partial': 'Partial'});
        final source = '{% $tag "partial" %}';

        expect(Template.parse(source, root: root).render(), 'Partial');
        expect(
          await Template.parse(source, root: root).renderAsync(),
          'Partial',
        );
      });

      test('loads with resolve when rendering synchronously', () {
        final root = _RecordingRoot({'partial': 'Partial'});

        Template.parse('{% $tag "partial" %}', root: root).render();

        expect(root.syncLoads, ['partial']);
        expect(root.asyncLoads, isEmpty);
      });

      test('loads with resolveAsync when rendering asynchronously', () async {
        final root = _RecordingRoot({'partial': 'Partial'});

        await Template.parse('{% $tag "partial" %}', root: root).renderAsync();

        expect(root.syncLoads, isEmpty);
        expect(root.asyncLoads, ['partial']);
      });

      test('propagates a TemplateNotFoundException from the root', () async {
        const root = _SyncOnlyRoot({});
        final template = Template.parse('{% $tag "missing" %}', root: root);
        final throwsNotFound = throwsA(isA<TemplateNotFoundException>());

        expect(() => template.render(), throwsNotFound);
        await expectLater(template.renderAsync(), throwsNotFound);
      });
    });
  }

  group('Template with an environment that has a root', () {
    final environment = Environment()
      ..setRoot(const _SyncOnlyRoot({'partial': 'Environment'}));
    const page = _SyncOnlyRoot({
      'page': '[{% render "partial" %}]',
      'partial': 'File',
    });

    test('parse loads partials from the environment root', () async {
      final template = Template.parse(
        '[{% render "partial" %}]',
        environment: environment,
      );

      expect(template.render(), '[Environment]');
      expect(await template.renderAsync(), '[Environment]');
    });

    test('parse prefers its own root over the environment root', () {
      final template = Template.parse(
        '[{% render "partial" %}]',
        root: const _SyncOnlyRoot({'partial': 'Template'}),
        environment: environment,
      );
      expect(template.render(), '[Template]');
    });

    test('fromFile prefers the root of the file over the environment root', () {
      final template = Template.fromFile(
        'page',
        page,
        environment: environment,
      );
      expect(template.render(), '[File]');
    });

    test('prefers a root set in environmentSetup over any other', () {
      void setup(Environment env) =>
          env.setRoot(const _SyncOnlyRoot({'partial': 'Setup'}));

      final parsed = Template.parse(
        '[{% render "partial" %}]',
        root: const _SyncOnlyRoot({'partial': 'Template'}),
        environment: environment,
        environmentSetup: setup,
      );
      final fromFile = Template.fromFile(
        'page',
        page,
        environment: environment,
        environmentSetup: setup,
      );

      expect(parsed.render(), '[Setup]');
      expect(fromFile.render(), '[Setup]');
    });
  });

  group('Liquid', () {
    test('loads partials from its root in templates it parses', () async {
      final liquid = Liquid(root: const _SyncOnlyRoot({'partial': 'Partial'}));
      final template = liquid.parse('[{% render "partial" %}]');
      const include = '[{% include "partial" %}]';

      expect(template.render(), '[Partial]');
      expect(await template.renderAsync(), '[Partial]');
      expect(liquid.renderString(include), '[Partial]');
      expect(await liquid.renderStringAsync(include), '[Partial]');
    });

    test('loads a file and its partials from its root', () {
      final liquid = Liquid(
        root: const _SyncOnlyRoot({
          'page': '[{% render "partial" %}]',
          'partial': 'Partial',
        }),
      );
      expect(liquid.parseFile('page').render(), '[Partial]');
    });

    test('prefers a root passed to parseFile over its own', () {
      final liquid = Liquid(
        root: const _SyncOnlyRoot({'page': 'Page', 'partial': 'Partial'}),
      );
      const fileRoot = _SyncOnlyRoot({
        'page': '[{% render "partial" %}]',
        'partial': 'File partial',
      });
      expect(liquid.parseFile('page', fileRoot).render(), '[File partial]');
    });

    group('with an environment that has a root', () {
      late Environment environment;

      setUp(() {
        environment = Environment()
          ..setRoot(const _SyncOnlyRoot({'partial': 'Environment'}));
      });

      test('prefers the environment root over its own', () async {
        final liquid = Liquid(root: const _SyncOnlyRoot({'partial': 'Liquid'}));
        final template = liquid.parse('[{% render "partial" %}]');

        expect(template.render({}, environment), '[Environment]');
        expect(await template.renderAsync({}, environment), '[Environment]');
      });

      group('and a template loaded from a file', () {
        final liquid = Liquid(
          root: const _SyncOnlyRoot({
            'page': '[{% render "partial" %}]',
            'partial': 'File',
          }),
        );

        test('prefers the root of the file over the environment root', () {
          expect(liquid.parseFile('page').render({}, environment), '[File]');
        });

        test('prefers a root set in environmentSetup over any other', () {
          final rendered = liquid
              .parseFile('page')
              .render(
                {},
                environment,
                (env) => env.setRoot(const _SyncOnlyRoot({'partial': 'Setup'})),
              );
          expect(rendered, '[Setup]');
        });
      });
    });
  });
}
