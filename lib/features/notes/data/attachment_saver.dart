import 'dart:typed_data';

import 'attachment_saver_stub.dart'
    if (dart.library.js_interop) 'attachment_saver_web.dart'
    if (dart.library.io) 'attachment_saver_io.dart'
    as impl;

/// Saves an attachment's bytes under [filename] and returns a human-readable
/// location (a file path on desktop/mobile, the file name on the web).
typedef AttachmentSaver = Future<String> Function({
  required Uint8List bytes,
  required String filename,
  String? mimeType,
});

Future<String> saveAttachmentFile({
  required Uint8List bytes,
  required String filename,
  String? mimeType,
}) {
  return impl.saveAttachmentFile(
    bytes: bytes,
    filename: filename,
    mimeType: mimeType,
  );
}
