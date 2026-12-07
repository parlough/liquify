@TestOn('!vm')
library;

import 'package:liquify/liquify.dart';
import 'package:test/test.dart';

void main() {
  test('FileSystemRoot throws on platforms without dart:io', () {
    expect(() => FileSystemRoot('templates'), throwsUnsupportedError);
  });
}
