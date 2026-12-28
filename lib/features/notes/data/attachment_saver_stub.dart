import 'dart:typed_data';

Future<String> saveAttachmentFile({
  required Uint8List bytes,
  required String filename,
  String? mimeType,
}) {
  throw UnsupportedError('Saving files is not supported on this platform.');
}
