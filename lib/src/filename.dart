import 'dart:convert';

/// The longest file name, in UTF-8 bytes, that Android and iOS file systems
/// accept.
const maxFilenameBytes = 255;

/// Throws [ArgumentError] unless [filename] is a single, plain path component,
/// so that the file is written directly in the cache directory.
void validateFilename(String filename) {
  if (filename.isEmpty) {
    throw ArgumentError.value(filename, 'filename', 'must not be empty');
  }
  if (filename == '.' || filename == '..') {
    throw ArgumentError.value(filename, 'filename', 'must not be . or ..');
  }
  if (filename.contains('/') ||
      filename.contains(r'\') ||
      filename.contains('\u0000')) {
    throw ArgumentError.value(
      filename,
      'filename',
      r'must not contain /, \ or NUL',
    );
  }
  if (utf8.encode(filename).length > maxFilenameBytes) {
    throw ArgumentError.value(
      filename,
      'filename',
      'must be at most $maxFilenameBytes bytes in UTF-8',
    );
  }
}
