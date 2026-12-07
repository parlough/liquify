/// The extensions that roots try appending, in order,
/// to a path without one, unless given others.
const List<String> defaultExtensions = ['.liquid', '.html'];

/// Returns an unmodifiable copy of [extensions],
/// or [defaultExtensions] if [extensions] is `null`.
///
/// Throws an [ArgumentError] if an extension isn't a
/// `.` followed by at least one character, or contains a separator.
List<String> extensionsOrDefault(List<String>? extensions) {
  if (extensions == null) return defaultExtensions;
  for (final extension in extensions) {
    if (extension.length < 2 ||
        !extension.startsWith('.') ||
        extension.contains('/') ||
        extension.contains(r'\')) {
      throw ArgumentError.value(
        extension,
        'extensions',
        'Must start with a "." followed by at least one character, '
            'with no "/" or "\\", such as ".liquid"',
      );
    }
  }
  return List.unmodifiable(extensions);
}
