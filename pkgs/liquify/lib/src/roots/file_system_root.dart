/// @docImport 'map_root.dart';
library;

import 'package:path/path.dart' as p;

import 'extensions.dart';
import 'paths.dart';
import 'read_file_stub.dart' if (dart.library.io) 'read_file_io.dart';
import 'root.dart';

/// A [Root] that loads templates from files under a base directory.
///
/// ```dart
/// final root = FileSystemRoot('templates');
///
/// // Loads the first of `templates/page`, `templates/page.liquid`,
/// // and `templates/page.html` that exists.
/// final template = Template.fromFile('page', root);
/// ```
///
/// Paths are relative to [basePath], and resolved against files
/// the same way a [MapRoot] resolves them against its keys:
///
/// - The path is normalized first, so `./header.liquid` and
///   `partials/../header.liquid` both match `header.liquid`.
/// - If no file matches and the path has no extension, such as `header`,
///   each extension is appended in order, `.liquid` then `.html` by default,
///   and the first match is loaded.
/// - An absolute path, a path that climbs out of [basePath] with `..`,
///   even if it climbs back in, and a path that can only name a directory,
///   such as `partials/`, match nothing.
///
/// If nothing matches, the template is missing,
/// and [throwOnMissing] decides whether that throws.
///
/// These rules only compare paths, so a symbolic link inside [basePath]
/// is followed, even if it points outside of it.
///
/// Files are read with `dart:io`, so this root isn't supported on the web.
/// There, use a [MapRoot] or extend [Root] instead.
final class FileSystemRoot extends Root {
  /// The absolute, normalized path of the directory that
  /// template paths are relative to.
  final String basePath;

  /// The extensions to try appending, in order, to a path without one.
  final List<String> _extensions;

  /// Whether a missing template throws a [TemplateNotFoundException],
  /// instead of resolving to a [Source.empty].
  final bool throwOnMissing;

  /// Creates a root that loads templates from the directory at [basePath].
  ///
  /// A relative [basePath] is resolved against the working directory
  /// when the root is created,
  /// as is a Windows path without a drive, such as `\templates`.
  /// If [extensions] is omitted, `.liquid` then `.html` are tried.
  ///
  /// Throws an [ArgumentError] if an extension isn't a
  /// `.` followed by at least one character, or contains a separator.
  /// Throws an [UnsupportedError] on platforms without `dart:io`,
  /// such as the web.
  FileSystemRoot(
    String basePath, {
    List<String>? extensions,
    this.throwOnMissing = false,
  }) : basePath = p.normalize(p.absolute(basePath)),
       _extensions = extensionsOrDefault(extensions) {
    if (!canReadFiles) {
      throw UnsupportedError(
        'FileSystemRoot requires dart:io, which this platform lacks. '
        'Use a MapRoot, or extend Root to load templates from elsewhere.',
      );
    }
  }

  /// The paths of the files that [path] could name,
  /// in the order to try them.
  Iterable<String> _candidates(String path) =>
      candidateFilePaths(p.context, basePath, path, _extensions);

  @override
  Source resolve(String path) {
    for (final file in _candidates(path)) {
      if (readFileSync(file) case final content?) {
        return Source(Uri.file(file), content);
      }
    }
    return _missing(path);
  }

  /// Asynchronously returns the template at [path], like [resolve],
  /// without blocking while reading files.
  @override
  Future<Source> resolveAsync(String path) async {
    for (final file in _candidates(path)) {
      if (await readFile(file) case final content?) {
        return Source(Uri.file(file), content);
      }
    }
    return _missing(path);
  }

  /// Throws a [TemplateNotFoundException] for [path] if [throwOnMissing],
  /// otherwise returns a [Source.empty].
  Source _missing(String path) {
    if (throwOnMissing) throw TemplateNotFoundException(path);
    return const Source.empty();
  }
}
