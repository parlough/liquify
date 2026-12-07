import 'dart:io';

import 'package:test/test.dart';

// For tests that create files in a temporary directory.
export 'dart:io' show Directory, File;

/// Creates a temporary directory that's deleted when the current test ends,
/// or when the current group ends if called from `setUpAll`.
Directory createTempDirectory() {
  final directory = Directory.systemTemp.createTempSync('liquify_test_');
  addTearDown(() => directory.deleteSync(recursive: true));
  return directory;
}

/// Writes [content] to the file at [path],
/// creating any directories that it's in.
File writeFile(String path, String content) => File(path)
  ..createSync(recursive: true)
  ..writeAsStringSync(content);
