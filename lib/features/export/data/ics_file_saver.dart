import 'ics_file_saver_stub.dart'
    if (dart.library.js_interop) 'ics_file_saver_web.dart'
    if (dart.library.io) 'ics_file_saver_io.dart'
    as impl;

/// Persists [content] as [filename] on the current platform and returns a
/// human-readable location (a file path on desktop/mobile, the file name on
/// the web).
Future<String> saveIcsFile({
  required String content,
  required String filename,
}) {
  return impl.saveIcsFile(content: content, filename: filename);
}
