import 'package:liquify/liquify.dart';
import 'package:test/test.dart';

void main() {
  test('loads a layout named by a variable', () async {
    final template = Template.parse(
      '{% layout name %}{% block content %}Child{% endblock %}',
      root: MapRoot({
        'base.liquid': 'Base: {% block content %}Default{% endblock %}',
      }),
      data: {'name': 'base.liquid'},
    );

    expect(template.render(), 'Base: Child');
    expect(await template.renderAsync(), 'Base: Child');
  });

  test('parses a layout and its parents with custom delimiters', () async {
    final liquid = Liquid(
      config: const LiquidConfig(
        tagStart: '[%',
        tagEnd: '%]',
        varStart: '[[',
        varEnd: ']]',
      ),
      root: MapRoot({
        'base.liquid': '[[ title ]]: [% block content %]Base[% endblock %]',
        'page.liquid': '[% layout "base.liquid" %]',
      }),
    );
    final template = liquid.parse('[% layout "page.liquid" %]');

    expect(template.render({'title': 'Title'}), 'Title: Base');
    expect(await template.renderAsync({'title': 'Title'}), 'Title: Base');
  });
}
