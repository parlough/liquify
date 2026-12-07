import 'package:liquify/src/evaluator.dart';
import 'package:liquify/liquify.dart';
import 'package:test/test.dart';
import '../support/shared.dart';

void main() {
  late Evaluator evaluator;

  setUp(() {
    evaluator = Evaluator(Environment());
    evaluator.context.setRoot(
      MapRoot({
        // Base layout template
        'layouts/base.liquid': '''
<!DOCTYPE html>
<html>
<head>
  <title>{% block title %}Default Title{% endblock %}</title>
  <link rel="stylesheet" href="/styles.css">
</head>
<body>
  <header>
    {% block header %}Default Header{% endblock %}
  </header>
  <main>
    {% block content %}Default Content{% endblock %}
  </main>
  <footer>
    {% block footer %}Default Footer{% endblock %}
  </footer>
  <script src="/main.js"></script>
</body>
</html>''',

        // Post layout template
        'layouts/post.liquid': '''
{% layout "layouts/base.liquid" %}
{% block title %}Post Title{% endblock %}
{% block content %}Post Content{% endblock %}
''',

        // Actual post template
        'posts/hello-world.liquid': '''
{% layout "layouts/post.liquid" %}
{% block content %}Hello, World!{% endblock %}
''',
      }),
    );
  });

  tearDown(() {
    evaluator.context.clear();
  });

  group('Nested Layouts', () {
    group('sync evaluation', () {
      test('nested layout inheritance', () async {
        await testParser(
          '''
          {% layout "posts/hello-world.liquid" %}
        ''',
          (document) {
            evaluator.evaluateNodes(document.children);
            expect(
              evaluator.buffer.toString().trim(),
              '''
<!DOCTYPE html>
<html>
<head>
  <title>Post Title</title>
  <link rel="stylesheet" href="/styles.css">
</head>
<body>
  <header>
    Default Header
  </header>
  <main>
    Hello, World!
  </main>
  <footer>
    Default Footer
  </footer>
  <script src="/main.js"></script>
</body>
</html>'''
                  .trim(),
            );
          },
        );
      });
    });
  });
}
