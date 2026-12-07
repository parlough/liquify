/// Whether files can be read on this platform,
/// which they can't without `dart:io`.
const bool canReadFiles = false;

/// Throws an [UnsupportedError],
/// because files can't be read without `dart:io`.
String? readFileSync(String path) => throw UnsupportedError(_unsupported);

/// Throws an [UnsupportedError],
/// because files can't be read without `dart:io`.
Future<String?> readFile(String path) => throw UnsupportedError(_unsupported);

/// The message of the errors thrown by this library.
const String _unsupported = "Files can't be read on platforms without dart:io.";
