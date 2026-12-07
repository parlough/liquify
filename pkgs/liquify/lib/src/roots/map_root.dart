/// @docImport 'file_system_root.dart';
library;

import 'package:path/path.dart' as p;

import 'extensions.dart';
import 'paths.dart';
import 'root.dart';

/// A [Root] that loads templates from an in-memory map of paths to content.
///
/// Useful for tests, examples, and templates bundled into code.
///
/// ```dart
/// final root = MapRoot({
///   'page.liquid': '{% render "partials/header" %}',
///   'partials/header.liquid': 'Hello, {{ name }}!',
/// });
///
/// // Loads `page.liquid`, which renders `partials/header.liquid`.
/// final template = Template.fromFile('page', root);
/// ```
///
/// Keys are relative paths, such as `partials/header.liquid`.
/// Paths are resolved against them the same way a [FileSystemRoot]
/// resolves them against files:
///
/// - The path is normalized first, so `./header.liquid` and
///   `partials/../header.liquid` both match `header.liquid`.
/// - If no key matches and the path has no extension, such as `header`,
///   each extension is appended in order, `.liquid` then `.html` by default,
///   and the first match is loaded.
/// - An absolute path, a path that climbs out of the map with `..`,
///   and a path that can only name a directory, such as `partials/`,
///   match nothing.
///
/// If nothing matches, the template is missing,
/// and [throwOnMissing] decides whether that throws.
/// Keys and paths use `/` as the separator on every platform.
final class MapRoot extends Root {
  /// The content of each template, keyed by path.
  final Map<String, String> _templates;

  /// Whether a missing template throws a [TemplateNotFoundException],
  /// instead of resolving to a [Source.empty].
  final bool throwOnMissing;

  /// The extensions to try appending, in order, to a path without one.
  final List<String> _extensions;

  /// Creates a root that loads templates from [templates].
  ///
  /// The map isn't copied, so later changes to it affect the root.
  /// If [extensions] is omitted, `.liquid` then `.html` are tried.
  ///
  /// Throws an [ArgumentError] if an extension isn't a
  /// `.` followed by at least one character, or contains a separator.
  MapRoot(
    Map<String, String> templates, {
    this.throwOnMissing = false,
    List<String>? extensions,
  }) : _templates = templates,
       _extensions = extensionsOrDefault(extensions);

  @override
  Source resolve(String path) {
    for (final key in candidatePaths(p.posix, path, _extensions)) {
      if (_templates[key] case final content?) {
        return Source(null, content);
      }
    }

    if (throwOnMissing) throw TemplateNotFoundException(path);
    return const Source.empty();
  }
}
