import 'dart:io';

/// Whether files can be read on this platform,
/// which they can with `dart:io`.
const bool canReadFiles = true;

/// Returns the content of the file at [path],
/// or `null` if there's no file there.
String? readFileSync(String path) {
  final file = File(path);
  return file.existsSync() ? file.readAsStringSync() : null;
}

/// Asynchronously returns the content of the file at [path],
/// or `null` if there's no file there.
Future<String?> readFile(String path) async {
  final file = File(path);
  return await file.exists() ? await file.readAsString() : null;
}
