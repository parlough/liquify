/// @docImport 'extensions.dart';
library;

import 'dart:math' show max;

import 'package:path/path.dart' as p;

/// Whether [path] could name a file, rather than only a directory.
///
/// A path can only name a directory if
/// it's empty, ends in a separator, or its last segment is `.` or `..`.
/// Segments are separated by `/`, and also by [separator],
/// such as `\` on Windows.
bool _namesFile(String path, String separator) {
  final start = max(path.lastIndexOf('/'), path.lastIndexOf(separator)) + 1;
  final name = path.substring(start);
  return name.isNotEmpty && name != '.' && name != '..';
}

/// The paths, relative to a root, of the templates that [path] could name,
/// in the order to try them, following the path rules of [context].
///
/// Starts with [path] normalized, so `./header` and `partials/../header`
/// both name `header`, then, if [path] has no extension,
/// that path with each of [extensions] appended.
/// None if [path] is absolute, can only name a directory,
/// or climbs out of the root with `..`, even if it climbs back in.
///
/// Each of [extensions] must contain no separators,
/// as [extensionsOrDefault] checks, so appending one can't
/// change which directory the path names.
Iterable<String> candidatePaths(
  p.Context context,
  String path,
  List<String> extensions,
) sync* {
  if (context.isAbsolute(path) || !_namesFile(path, context.separator)) {
    return;
  }
  final normalized = context.normalize(path);
  if (context.split(normalized).first == '..') return;

  yield normalized;
  if (context.extension(normalized).isEmpty) {
    for (final extension in extensions) {
      yield '$normalized$extension';
    }
  }
}

/// The paths of the files in [basePath] that [path] could name,
/// in the order to try them, following the path rules of [context].
///
/// The [candidatePaths] of [path], joined to [basePath],
/// which must be absolute and normalized.
Iterable<String> candidateFilePaths(
  p.Context context,
  String basePath,
  String path,
  List<String> extensions,
) => candidatePaths(
  context,
  path,
  extensions,
).map((candidate) => context.join(basePath, candidate));
